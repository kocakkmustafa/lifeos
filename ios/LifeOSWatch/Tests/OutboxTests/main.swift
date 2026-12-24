// L2-165 — plain unit tests of the watch outbox, without XCTest, so they run
// with swiftc on any Mac and in CI:
//   swiftc -o /tmp/outbox-tests ios/LifeOSWatch/LifeOSWatch/QuickIntentOutbox.swift \
//     ios/LifeOSWatch/Tests/OutboxTests/main.swift && /tmp/outbox-tests
// A failed check exits with 1.
import Foundation

var failures = 0
var checks = 0

func check(_ ok: Bool, _ what: String, line: Int = #line) {
  checks += 1
  if !ok {
    failures += 1
    print("FAIL line \(line): \(what)")
  }
}

let t0 = Date(timeIntervalSince1970: 1_800_000_000)
func at(_ seconds: TimeInterval) -> Date { t0.addingTimeInterval(seconds) }
var counter = 0
func nextId() -> String {
  counter += 1
  return "watch-intent-\(counter)"
}

// One tap: one id, kept until the phone answered.
do {
  var box = QuickIntentOutbox()
  let made = box.add(text: "  buy bread  ", owner: "tag-a", now: t0, makeId: nextId)
  check(made?.text == "buy bread", "words are trimmed")
  check(made?.owner == "tag-a", "owner tag kept")
  check(box.due(now: at(1)).map(\.id) == [made!.id], "due until answered")
  // No connection: nothing answered, the same id stays.
  check(box.answer(id: made!.id, result: nil) == .later, "no answer is later")
  check(box.answer(id: made!.id, result: "later") == .later, "later stays")
  check(box.due(now: at(60)).map(\.id) == [made!.id], "same id for every retry")
  // Delivered once: the words go.
  check(box.answer(id: made!.id, result: "accepted") == .delivered, "accepted")
  check(box.pending.isEmpty, "words gone after delivery")
}

// A retry after a lost answer is a duplicate on the phone: also delivered.
do {
  var box = QuickIntentOutbox()
  let made = box.add(text: "walk", owner: "tag-a", now: t0, makeId: nextId)!
  box.markSent(id: made.id, now: at(5))
  check(box.answer(id: made.id, result: "duplicate") == .delivered, "duplicate")
  check(box.pending.isEmpty, "gone")
}

// Final answers drop the words; nothing is retried.
for result in ["refused", "invalid", "notAllowed", "locked"] {
  var box = QuickIntentOutbox()
  let made = box.add(text: "x y", owner: "tag-a", now: t0, makeId: nextId)!
  check(box.answer(id: made.id, result: result) == .final, "\(result) is final")
  check(box.due(now: at(1)).isEmpty, "\(result) not retried")
}

// Retry window: nine minutes after the first send that reached a phone.
do {
  var box = QuickIntentOutbox()
  let made = box.add(text: "tea", owner: "tag-a", now: t0, makeId: nextId)!
  box.markSent(id: made.id, now: at(100))
  box.markSent(id: made.id, now: at(300))  // later sends keep the first time
  check(box.pending.first?.firstSentAt == at(100), "first send time kept")
  check(box.due(now: at(100 + 9 * 60 - 1)).count == 1, "inside the window")
  check(box.due(now: at(100 + 9 * 60)).isEmpty, "dropped at nine minutes")
  check(QuickIntentOutbox.retryWindow < 10 * 60, "below the phone's ten minutes")
}

// The phone said later (app closed, erasing): its clock starts again.
do {
  var box = QuickIntentOutbox()
  let made = box.add(text: "milk", owner: "tag-a", now: t0, makeId: nextId)!
  box.markSent(id: made.id, now: at(10))
  check(box.answer(id: made.id, result: "later") == .later, "later")
  check(box.pending.first?.firstSentAt == nil, "later resets the clock")
  check(box.due(now: at(3600)).count == 1, "still kept an hour later")
  box.markSent(id: made.id, now: at(20))
  box.unmarkSent(id: made.id)
  check(box.pending.first?.firstSentAt == nil, "not delivered resets the clock")
}

// After two sends an earlier one may have been accepted: later keeps the clock.
do {
  var box = QuickIntentOutbox()
  let made = box.add(text: "eggs", owner: "tag-a", now: t0, makeId: nextId)!
  box.markSent(id: made.id, now: at(10))  // accepted, answer lost
  box.markSent(id: made.id, now: at(40))  // phone restarted: later
  check(box.answer(id: made.id, result: "later") == .later, "later")
  check(box.pending.first?.firstSentAt == at(10), "clock kept after two sends")
  check(box.due(now: at(10 + 9 * 60)).isEmpty, "dropped in time: no second draft")
}

// Never reached a phone: waits up to a day.
do {
  var box = QuickIntentOutbox()
  _ = box.add(text: "later today", owner: "tag-a", now: t0, makeId: nextId)
  check(box.due(now: at(23 * 3600)).count == 1, "kept while offline")
  check(box.due(now: at(24 * 3600)).isEmpty, "gone after a day")
}

// No owner, empty or long words, a full box: no intent.
do {
  var box = QuickIntentOutbox()
  check(box.add(text: "hi there", owner: nil, now: t0, makeId: nextId) == nil, "no owner")
  check(box.add(text: "hi there", owner: "", now: t0, makeId: nextId) == nil, "empty owner")
  check(box.add(text: "   ", owner: "tag-a", now: t0, makeId: nextId) == nil, "empty words")
  let long = String(repeating: "a", count: QuickIntentOutbox.maxChars + 1)
  check(box.add(text: long, owner: "tag-a", now: t0, makeId: nextId) == nil, "too long")
  for _ in 0..<QuickIntentOutbox.maxPending {
    _ = box.add(text: "one", owner: "tag-a", now: t0, makeId: nextId)
  }
  check(box.pending.count == QuickIntentOutbox.maxPending, "filled")
  check(box.add(text: "one more", owner: "tag-a", now: t0, makeId: nextId) == nil, "full")
}

// Two taps are two ids.
do {
  var box = QuickIntentOutbox()
  let a = box.add(text: "same", owner: "tag-a", now: t0, makeId: nextId)!
  let b = box.add(text: "same", owner: "tag-a", now: t0, makeId: nextId)!
  check(a.id != b.id, "two taps, two ids")
}

// The default id fits the phone's id rule [A-Za-z0-9._-]{8,64}.
do {
  var box = QuickIntentOutbox()
  let made = box.add(text: "id rule", owner: "tag-a", now: t0)!
  let ok = made.id.range(of: "^[A-Za-z0-9._-]{8,64}$", options: .regularExpression) != nil
  check(ok, "default id fits the phone's rule")
}

// Another owner on the phone: words made for the old one go.
do {
  var box = QuickIntentOutbox()
  _ = box.add(text: "old", owner: "tag-a", now: t0, makeId: nextId)
  let keep = box.add(text: "new", owner: "tag-b", now: t0, makeId: nextId)!
  box.ownerChanged(to: "tag-b")
  check(box.pending.map(\.id) == [keep.id], "only the current owner's stay")
  box.ownerChanged(to: nil)
  check(box.pending.isEmpty, "signed out: nothing stays")
}

// Kept across a restart of the watch app.
do {
  var box = QuickIntentOutbox()
  let made = box.add(text: "saved", owner: "tag-a", now: t0, makeId: nextId)!
  box.markSent(id: made.id, now: at(3))
  let back = QuickIntentOutbox.decoded(box.encoded())
  check(back == box, "round trip")
  check(QuickIntentOutbox.decoded(Data("junk".utf8)).pending.isEmpty, "junk reads empty")
  check(QuickIntentOutbox.decoded(nil).pending.isEmpty, "nothing reads empty")
}

print("\(checks - failures)/\(checks) checks passed")
exit(failures == 0 ? 0 : 1)
