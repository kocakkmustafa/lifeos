package com.mustafakaankocak.lifeos

import android.net.Uri
import android.os.Bundle
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // YENİ-57: kurucu kararıyla ekran görüntüsü engellenmez; FLAG_SECURE yazılmaz.
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // FK6: fiş metni cihazda okunur (paketli ML Kit). Köprü dosyayı
        // yalnız okur; silme Dart tarafında, tarama bitince yapılır.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "lifeos.receipt.ocr")
            .setMethodCallHandler { call, result ->
                if (call.method != "readLines") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val path = call.argument<String>("path")
                if (path == null) {
                    result.error("invalid_arguments", null, null)
                    return@setMethodCallHandler
                }
                val image = try {
                    InputImage.fromFilePath(this, Uri.fromFile(File(path)))
                } catch (e: Exception) {
                    result.error("ocr_failed", null, null)
                    return@setMethodCallHandler
                }
                // 32 bit cihazlarda OCR kütüphanesi pakette yok (16 KiB kapısı,
                // build.gradle.kts): yükleme hatası Error'dur, Exception değil.
                try {
                    val recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
                    recognizer.process(image)
                        .addOnSuccessListener { text ->
                            result.success(receiptRows(text.textBlocks.flatMap { it.lines }))
                        }
                        .addOnFailureListener { result.error("ocr_failed", null, null) }
                        .addOnCompleteListener { recognizer.close() }
                } catch (e: Throwable) {
                    result.error("ocr_unavailable", null, null)
                }
            }
    }

    // ML Kit sütunları ayrı blok verebilir ("TOPLAM" solda, "*245,90" sağda).
    // Aynı yükseklikteki satırlar soldan sağa tek satıra birleştirilir.
    private fun receiptRows(lines: List<com.google.mlkit.vision.text.Text.Line>): List<String> {
        val boxed = lines.filter { it.boundingBox != null }
            .sortedWith(compareBy({ it.boundingBox!!.centerY() }, { it.boundingBox!!.left }))
        val rows = mutableListOf<MutableList<com.google.mlkit.vision.text.Text.Line>>()
        for (line in boxed) {
            val box = line.boundingBox!!
            val row = rows.lastOrNull()
            val anchor = row?.first()?.boundingBox
            if (row != null && anchor != null &&
                kotlin.math.abs(anchor.centerY() - box.centerY()) < minOf(anchor.height(), box.height()) / 2
            ) {
                row.add(line)
            } else {
                rows.add(mutableListOf(line))
            }
        }
        return rows.map { row -> row.sortedBy { it.boundingBox!!.left }.joinToString(" ") { it.text } } +
            lines.filter { it.boundingBox == null }.map { it.text }
    }
}
