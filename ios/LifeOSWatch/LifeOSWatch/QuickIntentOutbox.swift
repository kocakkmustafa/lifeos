import Foundation

/// L2-165 — the watch's outbox of quick intents (Foundation only, so the
/// logic is tested without a watch: `ios/LifeOSWatch/Tests`).
///
/// A tap makes ONE intent with an id made here; every retry carries the same
/// id, and the phone's gate answers a retry of an accepted id as `duplicate`,
/// so one tap is one draft on the phone. The phone decides; the watch only
/// asks and keeps the words until the phone answered:
/// - `accepted` or `duplicate`: delivered, the words go.
/// - `refused`, `invalid`, `notAllowed`, `locked`: final, the words go.
/// - anything else (`later`, no answer, no connection): kept, sent again.
///
/// The phone keeps an accepted id for ten minutes. So an intent stops being
/// retried nine minutes after a send whose outcome is unknown (it left, no
/// answer came): a retry after the phone forgot the id could make a second
/// draft. A `later` answer, or a send that surely did not arrive, starts that
/// clock again only when it answers the ONLY send so far: after two sends an
/// earlier one may have been accepted (its answer lost, the phone restarted
/// since), so the clock stays. An intent that never
/// reached a phone waits up to a day, then goes. Nothing of the phone
/// is kept here: no record, no health data, no key; only the owner tag the
/// phone sent and the person's own words until they are answered.
struct PendingIntent: Codable, Equatable {
  let id: String
  let text: String
  let owner: String
  let madeAt: Date
  var firstSentAt: Date?
  var sends: Int = 0
}

enum PhoneAnswer: Equatable {
  case delivered
  case final
  case later

  init(result: String?) {
    switch result {
    case "accepted", "duplicate": self = .delivered
    case "refused", "invalid", "notAllowed", "locked": self = .final
    default: self = .later
    }
  }
}

struct QuickIntentOutbox: Equatable {
  static let retryWindow: TimeInterval = 9 * 60
  static let waitLimit: TimeInterval = 24 * 60 * 60
  static let maxPending = 20
  static let maxChars = 500

  private(set) var pending: [PendingIntent] = []

  init(pending: [PendingIntent] = []) {
    self.pending = pending
  }

  /// A tap with [text]. Nil when there is no owner yet, the words are empty
  /// or too long, or too many wait already.
  mutating func add(
    text: String, owner: String?, now: Date, makeId: () -> String = { UUID().uuidString }
  ) -> PendingIntent? {
    let words = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard let owner, !owner.isEmpty, !words.isEmpty, words.count <= Self.maxChars,
      pending.count < Self.maxPending
    else { return nil }
    let intent = PendingIntent(id: makeId(), text: words, owner: owner, madeAt: now)
    pending.append(intent)
    return intent
  }

  /// What to send now; drops what may no longer be retried.
  mutating func due(now: Date) -> [PendingIntent] {
    pending.removeAll { intent in
      if let sent = intent.firstSentAt {
        return now.timeIntervalSince(sent) >= Self.retryWindow
      }
      return now.timeIntervalSince(intent.madeAt) >= Self.waitLimit
    }
    return pending
  }

  /// [id] left the watch while a phone was reachable.
  mutating func markSent(id: String, now: Date) {
    guard let i = pending.firstIndex(where: { $0.id == id }) else { return }
    if pending[i].firstSentAt == nil { pending[i].firstSentAt = now }
    pending[i].sends += 1
  }

  /// The phone's answer for [id]; returns what it meant.
  @discardableResult
  mutating func answer(id: String, result: String?) -> PhoneAnswer {
    let meaning = PhoneAnswer(result: result)
    if meaning == .later {
      unmarkSent(id: id)
    } else {
      pending.removeAll { $0.id == id }
    }
    return meaning
  }

  /// The phone took nothing for the only send of [id] so far (`later`, or
  /// not delivered): its clock starts again. After more sends it stays.
  mutating func unmarkSent(id: String) {
    guard let i = pending.firstIndex(where: { $0.id == id }), pending[i].sends <= 1 else { return }
    pending[i].firstSentAt = nil
    pending[i].sends = 0
  }

  /// The phone's owner changed: intents made for another owner would be
  /// refused there, so their words go now.
  mutating func ownerChanged(to owner: String?) {
    pending.removeAll { $0.owner != owner }
  }

  func encoded() -> Data? {
    try? JSONEncoder().encode(pending)
  }

  static func decoded(_ data: Data?) -> QuickIntentOutbox {
    guard let data, let list = try? JSONDecoder().decode([PendingIntent].self, from: data)
    else { return QuickIntentOutbox() }
    return QuickIntentOutbox(pending: list)
  }
}
