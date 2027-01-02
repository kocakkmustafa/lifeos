/// L2-063 — where a saved record came from, and the way back to the words.
///
/// Every record the story slice writes carries a small origin label and a
/// reference to the sentence it came from. Both are derived from the strip
/// item at the moment of the write, never guessed later. Pure Dart, no I/O.
library;

import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';

/// The origin label of one saved record.
enum RecordOrigin {
  /// Every saved value is in the person's words, read by a named rule from
  /// them, or typed in by the person in the strip.
  said,

  /// The record came from a source outside the story (requests/L2-151.md).
  fromSource,

  /// At least one saved value is neither in the words nor typed by the
  /// person: the profile currency, a day the story did not name.
  inferred,

  /// Made by the app from other records (no story writer produces it).
  computed,

  /// Written without the person's confirmation: the confirm switch is off and
  /// the rule of L2-055 let the item through.
  unconfirmed,
}

/// Conversions that take a value from somewhere else than the words.
const _inferred = {SourceConversion.profileCurrency};

/// The label of the shown proposal of [item].
RecordOrigin originOf(StripItem item) {
  if (item.source != null) return RecordOrigin.fromSource;
  for (final f in item.proposal.fields) {
    if (f.value == null) continue;
    // A value taken from elsewhere is inferred even when its number has a
    // place in the words ("85" said, the currency from the profile).
    if (_inferred.contains(f.conversion)) return RecordOrigin.inferred;
    if (f.span != null || f.conversion == SourceConversion.confirmed) continue;
    if (f.conversion == SourceConversion.dayWords ||
        f.conversion == SourceConversion.asWritten) {
      return RecordOrigin.inferred;
    }
  }
  return RecordOrigin.said;
}

/// The way back from a saved record to the words it came from.
class StoryOriginRef {
  const StoryOriginRef({
    required this.inputId,
    required this.itemId,
    required this.kindId,
    required this.origin,
    required this.story,
    required this.start,
    required this.end,
    this.entity,
    this.recordId,
  }) : assert(0 <= start && start <= end && end <= story.length);

  final String inputId;
  final String itemId;
  final String kindId;
  final RecordOrigin origin;

  /// The whole story as the person sent it (up to [maxStory] characters).
  final String story;

  /// The proposal's words in [story]; start == end when it has none.
  final int start;
  final int end;

  /// The entity the record is about, as the person confirmed it.
  final EntityRef? entity;

  /// The saved record ('<kindId>:<key>'), so a permanent delete of the
  /// record finds its entry ([StoryOriginStore.forgetRecord]).
  final String? recordId;

  /// Longer stories keep their first characters (the span is clipped).
  static const maxStory = 4000;

  String get words => story.substring(start, end);

  Map<String, Object?> toJson() => {
    'input': inputId,
    'item': itemId,
    'kind': kindId,
    'origin': origin.name,
    'story': story,
    'span': [start, end],
    if (entity != null) 'entity': entity!.toJson(),
    if (recordId != null) 'record': recordId,
  };

  static StoryOriginRef? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final origin = RecordOrigin.values.asNameMap()[raw['origin']];
    final story = raw['story'], span = raw['span'];
    final input = raw['input'], item = raw['item'], kind = raw['kind'];
    if (origin == null ||
        story is! String ||
        input is! String ||
        item is! String ||
        kind is! String ||
        span is! List ||
        span.length != 2 ||
        span[0] is! int ||
        span[1] is! int) {
      return null;
    }
    final start = span[0] as int, end = span[1] as int;
    if (start < 0 || start > end || end > story.length) return null;
    return StoryOriginRef(
      inputId: input,
      itemId: item,
      kindId: kind,
      origin: origin,
      story: story,
      start: start,
      end: end,
      entity: EntityRef.fromJson(raw['entity']),
      recordId: raw['record'] is String ? raw['record'] as String : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StoryOriginRef &&
      other.inputId == inputId &&
      other.itemId == itemId &&
      other.kindId == kindId &&
      other.origin == origin &&
      other.story == story &&
      other.start == start &&
      other.end == end &&
      other.entity == entity &&
      other.recordId == recordId;

  @override
  int get hashCode =>
      Object.hash(inputId, itemId, kindId, origin, story, start, end, entity);
}

/// The reference of the shown proposal of [item]; [entity] when it carries a
/// confirmed link. A source item and a temporary chat's item have no story:
/// their words are empty.
StoryOriginRef originRefOf(
  StripItem item, {
  EntityRef? entity,
  String? recordId,
  bool withoutAsking = false,
}) {
  // L2-057: a record saved out of a temporary chat stays (the person chose
  // it), but its origin points to no words.
  final text = item.source != null || item.input.temporary
      ? ''
      : item.input.text;
  final story = text.length > StoryOriginRef.maxStory
      ? text.substring(0, StoryOriginRef.maxStory)
      : text;
  final span = item.proposal.span;
  final start = span.start.clamp(0, story.length);
  final end = span.end.clamp(start, story.length);
  return StoryOriginRef(
    inputId: item.input.inputId,
    itemId: item.itemId,
    kindId: item.proposal.kindId,
    origin: withoutAsking ? RecordOrigin.unconfirmed : originOf(item),
    story: story,
    start: start,
    end: end,
    entity: entity,
    recordId: recordId,
  );
}
