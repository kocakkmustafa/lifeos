package com.mustafakaankocak.lifeos

import io.sentry.Attachment
import io.sentry.Breadcrumb
import io.sentry.Hint
import io.sentry.ITransportFactory
import io.sentry.OptionsContainer
import io.sentry.SendCachedEnvelopeFireAndForgetIntegration
import io.sentry.SendFireAndForgetOutboxSender
import io.sentry.Sentry
import io.sentry.SentryEnvelope
import io.sentry.SentryEvent
import io.sentry.SentryOptions
import io.sentry.android.core.SentryAndroidOptions
import io.sentry.hints.SubmissionResult
import io.sentry.protocol.DebugImage
import io.sentry.protocol.DebugMeta
import io.sentry.protocol.Mechanism
import io.sentry.protocol.Message
import io.sentry.protocol.Request
import io.sentry.protocol.SentryException
import io.sentry.protocol.SentryStackFrame
import io.sentry.protocol.SentryStackTrace
import io.sentry.protocol.SentryThread
import io.sentry.protocol.User
import io.sentry.transport.ITransport
import io.sentry.transport.RateLimiter
import io.sentry.util.HintUtils
import java.io.ByteArrayOutputStream
import java.io.File
import java.util.Collections
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertSame
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder

/**
 * L2-198. The real SDK runs here with a transport that keeps each envelope in
 * memory: the last step before the SDK stores or sends it. No network; every
 * value is invented and starts with "seeded".
 */
class CrashReportsTest {
    @get:Rule
    val folder = TemporaryFolder()

    private val envelopes = Collections.synchronizedList(mutableListOf<String>())
    private val passedOn = mutableListOf<Throwable>()
    private val system = Thread.UncaughtExceptionHandler { _, error -> passedOn += error }
    private var before: Thread.UncaughtExceptionHandler? = null

    @Before
    fun setUp() {
        before = Thread.getDefaultUncaughtExceptionHandler()
        Thread.setDefaultUncaughtExceptionHandler(system)
    }

    @After
    fun tearDown() {
        CrashReports.turnOff()
        Sentry.close()
        Thread.setDefaultUncaughtExceptionHandler(before)
    }

    /** As `sentry_flutter` starts it with `enableNativeCrashHandling = false`. */
    private fun startSdk() = Sentry.init { options: SentryOptions ->
        options.dsn = "https://public@sentry.invalid/1"
        options.release = "app@2.0.0"
        options.isEnableUncaughtExceptionHandler = false
        options.isAttachThreads = true
        options.flushTimeoutMillis = 1
        options.setTransportFactory(ITransportFactory { o, _ -> Memory(o) })
        options.beforeSend = SentryOptions.BeforeSendCallback { event, _ ->
            event.setTag("event.origin", "android")
            event
        }
    }

    private inner class Memory(private val options: SentryOptions) : ITransport {
        override fun send(envelope: SentryEnvelope, hint: Hint) {
            val out = ByteArrayOutputStream()
            options.serializer.serialize(envelope, out)
            envelopes += out.toString("UTF-8")
            (HintUtils.getSentrySdkHint(hint) as? SubmissionResult)?.setResult(true)
        }

        override fun flush(timeoutMillis: Long) = Unit
        override fun getRateLimiter(): RateLimiter? = null
        override fun close() = Unit
        override fun close(isRestarting: Boolean) = Unit
    }

    /**
     * What a crash in native code leaves on the phone, sent by the SDK's own
     * outbox sender while the SDK starts with the options of the app.
     */
    private fun startWithReportOfLastRun(): File {
        val id = "0123456789abcdef0123456789abcdef"
        val event = """{"event_id":"$id","platform":"native","level":"fatal",""" +
            """"sdk":{"name":"sentry.native.android.flutter","version":"1"},""" +
            """"tags":{"screen":"seeded-tag"},"extra":{"note":"seeded-extra"},""" +
            """"user":{"id":"seeded-user"},"breadcrumbs":[{"message":"seeded-crumb"}],""" +
            """"exception":{"values":[{"type":"SIGSEGV","value":"seeded-value",""" +
            """"mechanism":{"type":"signalhandler","handled":false},"stacktrace":{""" +
            """"registers":{"x0":"seeded-register"},""" +
            """"frames":[{"function":"save","instruction_addr":"0x10"}]}}]}}"""
        lateinit var left: File
        Sentry.init(OptionsContainer.create(SentryAndroidOptions::class.java)) { options ->
            options.cacheDirPath = folder.root.path
            options.release = "app@2.0.0"
            options.setTransportFactory(ITransportFactory { o, _ -> Memory(o) })
            CrashReports.configure(options, "https://public@sentry.invalid/1", "test")
            left = File(options.outboxPath!!, "$id.envelope")
            left.parentFile!!.mkdirs()
            left.writeText(
                """{"event_id":"$id"}""" + "\n" +
                    """{"type":"event","length":${event.toByteArray().size}}""" + "\n" + event + "\n",
            )
            options.addIntegration(
                SendCachedEnvelopeFireAndForgetIntegration(
                    SendFireAndForgetOutboxSender { options.outboxPath },
                ),
            )
        }
        return left
    }

    private fun crash(error: Throwable) =
        Thread.getDefaultUncaughtExceptionHandler()!!.uncaughtException(Thread.currentThread(), error)

    private fun inventedError(): Throwable =
        IllegalStateException("seeded-outer", NumberFormatException("seeded-cause")).apply {
            addSuppressed(RuntimeException("seeded-suppressed"))
        }

    @Test
    fun `an uncaught error is reported with type and stack, without its texts`() {
        startSdk()
        Sentry.configureScope { scope ->
            scope.setTag("screen", "seeded-tag")
            scope.setExtra("note", "seeded-extra")
            scope.setContexts("record", "seeded-context")
            scope.user = User().apply { id = "seeded-user" }
            scope.transaction = null
            scope.addAttachment(Attachment("seeded-attachment".toByteArray(), "seeded-file.txt"))
            scope.addBreadcrumb(Breadcrumb("seeded-crumb"))
        }
        assertTrue(CrashReports.turnOn())
        val error = inventedError()
        val name = Thread.currentThread().name
        Thread.currentThread().name = "seeded-thread"
        try {
            crash(error)
        } finally {
            Thread.currentThread().name = name
        }

        val report = envelopes.single()
        assertFalse(report, report.contains("seeded"))
        for (kept in listOf(
            "IllegalStateException", "NumberFormatException", "CrashReportsTest",
            "UncaughtExceptionHandler", "\"handled\":false", "app@2.0.0", "\"level\":\"fatal\"",
        )) {
            assertTrue("$kept in $report", report.contains(kept))
        }
        // Android's own handler still ends the app as before.
        assertSame(error, passedOn.single())
    }

    @Test
    fun `a native crash of the last run is reported at the start, without its texts`() {
        val left = startWithReportOfLastRun()
        // The SDK deletes the file once it is sent; nothing else is called here.
        val end = System.nanoTime() + 5_000_000_000
        while (left.exists() && System.nanoTime() < end) Thread.sleep(10)
        assertFalse(left.exists())

        val report = envelopes.single()
        assertFalse(report, report.contains("seeded"))
        for (kept in listOf(
            "SIGSEGV", "signalhandler", "\"handled\":false", "\"function\":\"save\"",
            "\"instruction_addr\":\"0x10\"", "\"level\":\"fatal\"",
        )) {
            assertTrue("$kept in $report", report.contains(kept))
        }
    }

    @Test
    fun `the SDK starts with what Dart allows and without handlers of its own`() {
        val options = SentryAndroidOptions()
        CrashReports.configure(options, "https://public@sentry.invalid/1", "test")
        assertEquals("https://public@sentry.invalid/1", options.dsn)
        assertEquals("test", options.environment)
        assertNotNull(options.beforeSend)
        assertFalse(options.isEnableAutoSessionTracking)
        assertFalse(options.isSendDefaultPii)
        assertFalse(options.isEnableUncaughtExceptionHandler)
        assertFalse(options.isAnrEnabled)
        assertFalse(options.isEnableNetworkEventBreadcrumbs)
        assertFalse(options.isEnableSystemEventBreadcrumbs)
        assertFalse(options.isEnableUserInteractionBreadcrumbs)
        assertFalse(options.isEnableAutoTraceIdGeneration)
        // A crash in native code stays reported.
        assertTrue(options.isEnableNdk)
    }

    @Test
    fun `without the call from Dart no handler is set`() {
        startSdk()
        assertSame(system, Thread.getDefaultUncaughtExceptionHandler())
        crash(inventedError())
        assertTrue(envelopes.isEmpty())
    }

    @Test
    fun `nothing is set while the SDK is not running`() {
        assertFalse(CrashReports.turnOn())
        assertSame(system, Thread.getDefaultUncaughtExceptionHandler())
    }

    @Test
    fun `off - the handler is gone and an event is dropped`() {
        startSdk()
        CrashReports.turnOn()
        CrashReports.turnOff()
        assertSame(system, Thread.getDefaultUncaughtExceptionHandler())
        crash(inventedError())
        Sentry.captureException(inventedError())
        assertTrue(envelopes.isEmpty())
    }

    @Test
    fun `closing the SDK takes the handler out`() {
        startSdk()
        CrashReports.turnOn()
        Sentry.close()
        assertSame(system, Thread.getDefaultUncaughtExceptionHandler())
        crash(inventedError())
        assertTrue(envelopes.isEmpty())
    }

    @Test
    fun `on twice makes one report, and it works again after a restart`() {
        startSdk()
        CrashReports.turnOn()
        CrashReports.turnOn()
        crash(inventedError())
        assertEquals(1, envelopes.size)

        startSdk() // a second start without a close, as with a new Flutter engine
        assertTrue(CrashReports.turnOn())
        crash(IllegalArgumentException("seeded-second"))
        assertEquals(2, envelopes.size)

        CrashReports.turnOff()
        Sentry.close()
        startSdk()
        assertTrue(CrashReports.turnOn())
        crash(UnsupportedOperationException("seeded-third"))
        assertEquals(3, envelopes.size)
        assertFalse(envelopes.any { it.contains("seeded") })
    }

    @Test
    fun `every other text field of a report is left out, what reads the stack is kept`() {
        startSdk()
        CrashReports.turnOn()
        val frame = SentryStackFrame().apply {
            function = "save"
            module = "Store"
            filename = "Store.kt"
            lineno = 7
            instructionAddr = "0x10"
            imageAddr = "0x20"
            contextLine = "seeded-line"
            preContext = listOf("seeded-pre")
            postContext = listOf("seeded-post")
            vars = mapOf("name" to "seeded-var")
            unknown = mapOf("later" to "seeded-frame-field")
        }
        val stack = SentryStackTrace(listOf(frame)).apply {
            registers = mapOf("x0" to "seeded-register")
            unknown = mapOf("later" to "seeded-stack-field")
        }
        val event = SentryEvent().apply {
            message = Message().apply { message = "seeded-message"; params = listOf("seeded-param") }
            logger = "seeded-logger"
            transaction = "seeded-route"
            serverName = "seeded-host"
            fingerprints = listOf("seeded-fingerprint")
            setModule("seeded-module", "1")
            request = Request().apply { url = "https://seeded.invalid" }
            unknown = mapOf("later" to "seeded-field")
            exceptions = listOf(
                SentryException().apply {
                    type = "SIGSEGV"
                    value = "seeded-value"
                    stacktrace = stack
                    unknown = mapOf("later" to "seeded-error-field")
                    mechanism = Mechanism().apply {
                        type = "signalhandler"
                        isHandled = false
                        description = "seeded-description"
                        helpLink = "seeded-link"
                        meta = mapOf("code" to "seeded-meta")
                        data = mapOf("path" to "seeded-data")
                    }
                },
            )
            threads = listOf(
                SentryThread().apply {
                    id = 2
                    name = "seeded-name"
                    state = "seeded-state"
                    isCrashed = true
                    stacktrace = stack
                },
            )
            breadcrumbs = listOf(
                Breadcrumb().apply {
                    category = "app.lifecycle"
                    type = "navigation"
                    message = "seeded-crumb"
                    setData("state", "paused")
                    setData("more", "seeded-crumb-data")
                },
                Breadcrumb().apply {
                    category = "app.lifecycle"
                    type = "navigation"
                    setData("state", "seeded-state-value")
                },
            )
            debugMeta = DebugMeta().apply {
                images = listOf(DebugImage().apply { type = "elf"; debugId = "id-1" })
            }
        }
        val hint = Hint().apply {
            addAttachment(Attachment("seeded-a".toByteArray(), "seeded-a.txt"))
            screenshot = Attachment("seeded-b".toByteArray(), "seeded-b.png")
            viewHierarchy = Attachment("seeded-c".toByteArray(), "seeded-c.json")
            threadDump = Attachment("seeded-d".toByteArray(), "seeded-d.txt")
        }
        val id = Sentry.captureEvent(event, hint)
        assertNotNull(id)

        val report = envelopes.single()
        assertFalse(report, report.contains("seeded"))
        for (kept in listOf(
            "$id", "SIGSEGV", "signalhandler", "\"function\":\"save\"", "\"lineno\":7",
            "\"instruction_addr\":\"0x10\"", "\"image_addr\":\"0x20\"", "id-1",
            "\"crashed\":true", "\"state\":\"paused\"",
        )) {
            assertTrue("$kept in $report", report.contains(kept))
        }
    }
}
