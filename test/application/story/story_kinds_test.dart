import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_switch.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';

class _Kind implements StoryKind {
  _Kind(this.id, {this.release = KindRelease.off});
  @override
  final String id;
  @override
  final KindRelease release;
  @override
  int get version => 1;
  @override
  Set<MessageRoute> get routes => const {MessageRoute.record};
  @override
  Set<String> get replaces => const {};
  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) => const [];
  @override
  ModelRow toModelRow(Proposal p) => const ModelRow();
  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) => const [];
  @override
  Proposal? fromModel(Map<String, Object?> row, int i, StoryContext ctx) =>
      null;
  @override
  KindWriter get writer => throw UnimplementedError();
  @override
  List<KindTotal> get totals => const [];
}

void main() {
  test('the slice is off and the app gets no kind', () {
    expect(kStorySlice, isFalse);
    expect(StoryKinds.live().all, isEmpty);
  });

  test('the list files are not read while the slice is off', () {
    var read = false;
    final k = StoryKinds.liveFrom(
      sliceOn: false,
      listed: () {
        read = true;
        return [_Kind('a', release: KindRelease.on)];
      },
    );
    expect(k.all, isEmpty);
    expect(read, isFalse);
  });

  test('with the slice on only kinds whose release is on pass', () {
    final k = StoryKinds.liveFrom(
      sliceOn: true,
      listed: () => [_Kind('off'), _Kind('on', release: KindRelease.on)],
    );
    expect(k.all.map((e) => e.id), ['on']);
    expect(k.byId('on'), isNotNull);
    expect(k.byId('off'), isNull);
  });

  test('a kind id registered twice fails', () {
    expect(
      () => StoryKinds.forTest([_Kind('a'), _Kind('a')]),
      throwsStateError,
    );
    expect(
      () => StoryKinds.liveFrom(
        sliceOn: true,
        listed: () => [
          _Kind('a', release: KindRelease.on),
          _Kind('a', release: KindRelease.on),
        ],
      ),
      throwsStateError,
    );
  });

  test('every list file is empty or holds unique ids, and all are off', () {
    final listed = allListedKinds();
    expect({for (final k in listed) k.id}.length, listed.length);
    for (final k in listed) {
      expect(k.release, KindRelease.off, reason: k.id);
    }
  });

  test('parts are placed left to right, equal parts get two starts', () {
    const text = 'su içtim, su içtim';
    final routed = RoutedMessage(text, const [
      RoutedPart('su içtim', MessageRoute.record, 'tr'),
      RoutedPart('su içtim', MessageRoute.record, 'tr'),
      RoutedPart('yok', MessageRoute.record, 'tr'),
    ], 'tr');
    final parts = storyPartsOf(text, routed);
    expect(parts.map((p) => p.start), [0, 10, -1]);
    expect(parts[1].span, const SourceSpan(10, 18));
    expect(parts[2].span, isNull);
  });
}
