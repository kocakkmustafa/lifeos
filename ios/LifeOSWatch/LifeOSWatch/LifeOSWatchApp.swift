import Combine
import SwiftUI
import WatchConnectivity

/// L2-165 — the LifeOS watch app: one tap on "Tell LifeOS" opens the
/// system's text input (dictation); the words go to the iPhone as a quick
/// intent `{id, text, owner}` (`WatchIntentBridge` in the iPhone app). The
/// phone decides; the watch keeps only the owner tag the phone sent and the
/// words until the phone answered (`QuickIntentOutbox`). Nothing of the
/// phone is shown or kept here.
@main
struct LifeOSWatchApp: App {
  @StateObject private var link = PhoneLink()

  var body: some Scene {
    WindowGroup {
      TellView()
        .environmentObject(link)
    }
  }
}

struct TellView: View {
  @EnvironmentObject private var link: PhoneLink
  @Environment(\.scenePhase) private var phase
  private let tick = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

  var body: some View {
    VStack(spacing: 8) {
      if link.owner == nil {
        Text("watch.noOwner")
          .multilineTextAlignment(.center)
      } else {
        TextFieldLink(prompt: Text("watch.prompt")) {
          Label("watch.tell", systemImage: "mic")
        } onSubmit: { words in
          link.tell(words)
        }
      }
      if let line = link.statusLine {
        Text(line)
          .font(.footnote)
          .foregroundStyle(.secondary)
          .multilineTextAlignment(.center)
      }
    }
    .padding()
    .onAppear { link.retry() }
    .onChange(of: phase) { _, now in if now == .active { link.retry() } }
    .onReceive(tick) { _ in if phase == .active { link.retry() } }
  }
}

/// The watch side of the session: owner tag in, intents out, one answer per
/// id back. Sends only while the phone is reachable; whatever is not
/// answered stays in the outbox and is sent again when the phone is back.
final class PhoneLink: NSObject, ObservableObject, WCSessionDelegate {
  @Published private(set) var owner: String?
  @Published private(set) var statusLine: String?

  private static let outboxKey = "lifeos.watch.outbox"
  private static let ownerKey = "lifeos.watch.owner"
  private let defaults = UserDefaults.standard
  private var outbox: QuickIntentOutbox
  private var inFlight = Set<String>()

  override init() {
    outbox = QuickIntentOutbox.decoded(defaults.data(forKey: Self.outboxKey))
    owner = defaults.string(forKey: Self.ownerKey)
    super.init()
    if WCSession.isSupported() {
      WCSession.default.delegate = self
      WCSession.default.activate()
    }
    refreshStatus(last: nil)
  }

  func tell(_ words: String) {
    guard outbox.add(text: words, owner: owner, now: Date()) != nil else { return }
    save()
    refreshStatus(last: nil)
    flush()
  }

  /// The app came to the front: whatever waits is tried again.
  func retry() {
    flush()
  }

  private func flush() {
    let session = WCSession.default
    let due = outbox.due(now: Date())
    save()
    guard session.activationState == .activated, session.isReachable else {
      refreshStatus(last: nil)
      return
    }
    for intent in due where !inFlight.contains(intent.id) {
      inFlight.insert(intent.id)
      outbox.markSent(id: intent.id, now: Date())
      save()
      let message: [String: Any] = ["id": intent.id, "text": intent.text, "owner": intent.owner]
      session.sendMessage(
        message,
        replyHandler: { reply in
          DispatchQueue.main.async {
            self.inFlight.remove(intent.id)
            let meaning = self.outbox.answer(id: intent.id, result: reply["result"] as? String)
            self.save()
            self.refreshStatus(last: meaning)
          }
        },
        errorHandler: { error in
          DispatchQueue.main.async {
            self.inFlight.remove(intent.id)
            // Surely not delivered: the phone took nothing, its clock restarts.
            if (error as? WCError)?.code == .notReachable {
              self.outbox.unmarkSent(id: intent.id)
              self.save()
            }
            self.refreshStatus(last: .later)
          }
        })
    }
  }

  private func save() {
    defaults.set(outbox.encoded(), forKey: Self.outboxKey)
  }

  private func refreshStatus(last: PhoneAnswer?) {
    let waiting = outbox.pending.count
    if waiting > 0 {
      statusLine = String(
        format: NSLocalizedString("watch.waiting %lld", comment: ""), waiting)
    } else if last == .delivered {
      statusLine = NSLocalizedString("watch.sent", comment: "")
    } else if last == .final {
      statusLine = NSLocalizedString("watch.notTaken", comment: "")
    } else {
      statusLine = nil
    }
  }

  private func takeOwner(from context: [String: Any]) {
    let tag = (context["owner"] as? String).flatMap { $0.isEmpty ? nil : $0 }
    DispatchQueue.main.async {
      if tag != self.owner {
        self.owner = tag
        self.defaults.set(tag, forKey: Self.ownerKey)
        self.outbox.ownerChanged(to: tag)
        self.save()
        self.refreshStatus(last: nil)
      }
      self.flush()
    }
  }

  func session(
    _ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState,
    error: Error?
  ) {
    takeOwner(from: session.receivedApplicationContext)
  }

  func session(_ session: WCSession, didReceiveApplicationContext context: [String: Any]) {
    takeOwner(from: context)
  }

  func sessionReachabilityDidChange(_ session: WCSession) {
    DispatchQueue.main.async { self.flush() }
  }
}
