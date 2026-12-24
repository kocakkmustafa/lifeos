import 'package:hive_ce/hive.dart';

/// What an account answered about taking over the guest area's memory.
enum GuestMemoryAnswer {
  /// "Keep it apart". Nothing moved; it can still be moved from Settings.
  separate,

  /// "Move it". Written BEFORE the first row moves, so an interrupted move is
  /// finished for this same account and no other.
  moving,

  /// Everything that could move has moved.
  moved,
}

/// L2-022: one account's answer, kept in the encrypted memory box next to the
/// facts it is about, under `<scope>::~guest-memory-move`.
///
/// Living under the account's own prefix it disappears with the account: a
/// move can never be resumed into an account that was deleted. The row has no
/// `id`, so it is not a fact, and it carries the content-free marker flag that
/// keeps it out of the data export.
final class GuestMemoryJob {
  const GuestMemoryJob({
    required this.scope,
    required this.answer,
    required this.at,
    this.cells,
    this.people,
    this.brainDone = false,
    this.factsDone = false,
  });

  final String scope;
  final GuestMemoryAnswer answer;

  /// When the person answered. Without [cells], a move resumed later leaves
  /// cells recorded after this moment alone: they were not part of the question.
  final DateTime at;

  /// The brain cells the answer was about, stored id -> version, until the
  /// brain part is done. [at] alone does not tell: a day report is dated to its
  /// day and a goal to its start, not to the moment it was written, and a report
  /// written again keeps its id.
  /// Null: not noted.
  final Map<String, String>? cells;

  /// L2-083: ids of the guest's people cards the answer was about; a card
  /// the guest makes later stays with the guest. They move before the brain
  /// part is noted done. Null: not noted, no card moves.
  final List<String>? people;
  final bool brainDone;
  final bool factsDone;

  bool get isMoving => answer == GuestMemoryAnswer.moving;

  /// This job with the finished parts added; it turns into [
  /// GuestMemoryAnswer.moved] once both are.
  GuestMemoryJob done({bool brain = false, bool facts = false}) {
    final b = brainDone || brain;
    final f = factsDone || facts;
    return GuestMemoryJob(
      scope: scope,
      answer: b && f ? GuestMemoryAnswer.moved : answer,
      at: at,
      cells: b ? null : cells,
      people: b ? null : people,
      brainDone: b,
      factsDone: f,
    );
  }

  static const _suffix = '::~guest-memory-move';
  static const _version = 1;

  static String keyOf(String scope) => '$scope$_suffix';

  static GuestMemoryJob? read(Box<Map> box, String scope) =>
      _parse(scope, box.get(keyOf(scope)));

  /// Unfinished moves of every account of this device.
  static List<GuestMemoryJob> unfinished(Box<Map> box) => [
    for (final key in box.keys)
      if (key is String && key.endsWith(_suffix))
        if (read(box, key.substring(0, key.length - _suffix.length))
            case final job? when job.isMoving)
          job,
  ];

  Future<void> save(Box<Map> box) async {
    await box.put(keyOf(scope), {
      'v': _version,
      'answer': answer.name,
      'at': at.millisecondsSinceEpoch,
      'cells': ?cells,
      'people': ?people,
      'brain': brainDone,
      'facts': factsDone,
      'rejectionMarker': true,
    });
    await box.flush();
  }

  static GuestMemoryJob? _parse(String scope, Map? raw) {
    if (raw == null || raw['v'] != _version) return null;
    final answer = GuestMemoryAnswer.values.asNameMap()[raw['answer']];
    final at = raw['at'];
    final cells = raw['cells'];
    final people = raw['people'];
    if (answer == null || at is! int) return null;
    return GuestMemoryJob(
      scope: scope,
      answer: answer,
      at: DateTime.fromMillisecondsSinceEpoch(at),
      cells: cells is Map ? cells.map((k, v) => MapEntry('$k', '$v')) : null,
      people: people is List ? [for (final id in people) '$id'] : null,
      brainDone: raw['brain'] == true,
      factsDone: raw['facts'] == true,
    );
  }
}
