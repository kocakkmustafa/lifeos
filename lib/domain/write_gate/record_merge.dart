/// Two living versions of one record, by the rule of its form (L2-230): what
/// stands and what is kept to be looked at.
///
/// Rust twin: `rust/crate/src/record_conflicts/merge.rs`.
part of 'record_conflicts.dart';

/// One candidate of a value: [key] is what is weighed, [text] all it says.
final class _Side {
  _Side(this.key, this.text, this.at, this.device, this.map);
  final String key;
  final String text;
  final int at;
  final String device;
  final Map<String, Object?> map;

  /// Said on both sides: made of the writings of both.
  _Side and(_Side o) => _Side(key, text, at, device, {
    ...map,
    'writings': RecordVersion.inOrder(together(_namesIn(map), _namesIn(o.map))),
  });

  /// This one, under the writings of [o].
  _Side by(_Side o) => _Side(key, text, at, device, {
    ...map,
    'writings': RecordVersion.inOrder(_namesIn(o.map)),
  });

  /// The very same writing. A value chosen again is a new one.
  late final String identity = '$at|$device|$text';

  int compareTo(_Side o) {
    for (final c in [
      at.compareTo(o.at),
      device.compareTo(o.device),
      text.compareTo(o.text),
    ]) {
      if (c != 0) return c;
    }
    return 0;
  }
}

/// The server's candidates without those this phone took away, and those this
/// phone added, both measured from [base]. [mine] and [theirs] are what the
/// other side had not behind it; [allMine] and [allTheirs] what each offered: a
/// value that only the other side settled was taken away by nobody. [before] is
/// all [base] has behind it: what began since and loses is kept, changed or not.
(List<_Side> result, List<_Side> kept) _weigh(
  List<_Side> base,
  Writings before,
  List<_Side> mine,
  List<_Side> theirs,
  List<_Side> allMine,
  List<_Side> allTheirs,
) {
  bool has(List<_Side> list, _Side s) => list.any((x) => x.key == s.key);
  bool known(_Side s) => base.any((x) => x.key == s.key && x.text == s.text);
  bool begun(_Side s) => !hasAll(before, beginningsIn(_namesIn(s.map)));
  var result = [
    for (final t in theirs)
      if (!has(base, t) || has(allMine, t))
        switch (mine.where((m) => m.key == t.key).firstOrNull) {
          null => t,
          final m when m.text != t.text && known(t) => m,
          final m when m.text != t.text && known(m) => t,
          final m when m.text != t.text => m.compareTo(t) > 0 ? m : t,
          final m => m.compareTo(t) > 0 ? m.and(t) : t.and(m),
        },
    for (final m in mine)
      if (!has(theirs, m) && (!has(base, m) || has(allTheirs, m))) m,
  ];
  // Both settled the same choice differently: the one stored first counts.
  if (result.isEmpty) result = theirs;
  if (result.length > kOpenSidesLimit) {
    result = result.sublist(0, kOpenSidesLimit);
  }
  final standing = {for (final r in result) r.text};
  final seen = {for (final b in base) b.identity};
  final kept = [
    for (final s in [...mine, ...theirs])
      if ((!seen.contains(s.identity) || begun(s)) && standing.add(s.text)) s,
  ];
  // Every phone writes the sides in one order.
  result.sort((a, b) {
    final byKey = a.key.compareTo(b.key);
    return byKey != 0 ? byKey : a.compareTo(b);
  });
  return (result, kept);
}

/// [twins]: two ids of one thing, so the moments they were made at are no
/// difference. [all]: both as they were before [_cut].
(RecordVersion, List<KeptVersion>) _merge(
  RecordVersion? base,
  RecordVersion mine,
  RecordVersion theirs, {
  required bool twins,
  required (RecordVersion, RecordVersion) all,
}) {
  final form =
      recordSyncFormOf(mine.form) ?? RecordSyncForm(mine.form, RecordRule.text);
  return switch (recordRuleOf(form, mine.payload)) {
    RecordRule.value => _mergeValues(form, base, mine, theirs, all, twins),
    RecordRule.parts => _mergeParts(form, base, mine, theirs, all, twins),
    RecordRule.set => _mergeSet(form, base, mine, theirs, twins),
    RecordRule.text => _later(form, base, mine, theirs, twins),
    RecordRule.later => (
      _later(form, base, mine, theirs, twins).$1,
      const <KeptVersion>[],
    ),
  };
}

/// The changed one; of two changed ones the later. The other is kept.
(RecordVersion, List<KeptVersion>) _later(
  RecordSyncForm form,
  RecordVersion? base,
  RecordVersion mine,
  RecordVersion theirs,
  bool twins, {
  RecordVersion Function(RecordVersion v)? of,
}) {
  String said(RecordVersion v) =>
      contentTextOf(of == null ? v : of(v), times: !twins);
  final (m, t) = (said(mine), said(theirs));
  if (base != null) {
    final b = said(base);
    // Deleted and brought back since: no change, but somebody meant it.
    List<KeptVersion> lost(RecordVersion v) =>
        m == t ||
            hasAll(base.gone, v.gone) &&
                hasAll(knownOf(base), beginningsIn(writingsOf(v)))
        ? const []
        : [KeptVersion(kWholeRecord, v.toMap())];
    if (t == b && m != b) return (mine, lost(theirs));
    if (m == b) return (theirs, lost(mine));
  }
  final beats = form.beats;
  final bool takesMine;
  if (beats != null &&
      (mine.payload[beats] == true) != (theirs.payload[beats] == true)) {
    takesMine = mine.payload[beats] == true;
  } else {
    takesMine = compareVersions(_fact(mine), _fact(theirs)) > 0;
  }
  return (
    takesMine ? mine : theirs,
    m == t
        ? const []
        : [KeptVersion(kWholeRecord, (takesMine ? theirs : mine).toMap())],
  );
}

VersionFact _fact(RecordVersion v) => VersionFact(
  owner: '',
  recordId: v.id,
  state: VersionState.live,
  updatedAtMs: v.updatedAt,
  deviceId: v.deviceId,
  contentKey: contentKeyOf(v),
  changed: true,
);

Object? _field(RecordVersion v, String name) =>
    name == 'localDay' ? v.localDay : v.payload[name];

(RecordVersion, List<KeptVersion>) _mergeValues(
  RecordSyncForm form,
  RecordVersion? base,
  RecordVersion mine,
  RecordVersion theirs,
  (RecordVersion, RecordVersion) all,
  bool twins,
) {
  List<_Side> sides(RecordVersion v) => [
    for (final c in v.candidates)
      _Side(
        canonicalText([for (final f in form.fields) _field(c, f)]),
        contentTextOf(c, times: !twins),
        c.updatedAt,
        c.deviceId,
        {
          ...c.asSide(),
          'writings': RecordVersion.inOrder(
            c.writings.isEmpty ? v.writings : c.writings,
          ),
        },
      ),
  ];
  // A value picked again counts as written again: it is kept when it loses.
  final (result, lost) = _weigh(
    base == null ? const [] : sides(base),
    base == null ? const {} : knownOf(base),
    sides(mine),
    sides(theirs),
    sides(all.$1),
    sides(all.$2),
  );
  // The record around the sides is the same on both, but for its start.
  final frame = theirs.copyWith(open: const {});
  final kept = [
    for (final s in lost)
      KeptVersion(kWholeRecord, frame.ofSide(s.map).toMap()),
  ];
  if (result.length == 1) return (frame.ofSide(result.single.map), kept);
  final common = twins ? null : _commonOf(base, theirs);
  return (
    (common ?? frame.ofSide(result.first.map)).copyWith(
      open: {
        kWholeRecord: OpenChoice(
          base: common == null
              ? null
              : {for (final f in form.fields) f: ?_field(common, f)},
          sides: [for (final s in result) s.map],
        ),
      },
    ),
    kept,
  );
}

/// The last version both sides knew, settled; null = there was none.
RecordVersion? _commonOf(RecordVersion? base, RecordVersion theirs) {
  for (final v in [theirs, ?base]) {
    final open = v.open[kWholeRecord];
    if (open != null) {
      return open.base == null ? null : v.copyWith(open: const {});
    }
  }
  return base;
}

(RecordVersion, List<KeptVersion>) _mergeParts(
  RecordSyncForm form,
  RecordVersion? base,
  RecordVersion mine,
  RecordVersion theirs,
  (RecordVersion, RecordVersion) all,
  bool twins,
) {
  RecordVersion rest(RecordVersion v) => _rest(form, v);
  final (frame, lost) = _later(form, base, mine, theirs, twins, of: rest);
  final kept = [...lost];
  final payload = rest(frame).payload;
  final open = <String, OpenChoice>{};

  List<_Side> sides(RecordVersion v, String part) => [
    for (final side
        in v.open[part]?.sides ??
            [
              {
                'value': v.payload[part],
                'updatedAt': v.updatedAt,
                'deviceId': v.deviceId,
              },
            ])
      _Side(
        canonicalText(side['value']),
        canonicalText(side['value']),
        side['updatedAt']! as int,
        side['deviceId']! as String,
        {'writings': RecordVersion.inOrder(v.writings), ...side},
      ),
  ];
  bool unsaid(List<_Side> s) =>
      s.length == 1 &&
      switch (s.single.map['value']) {
        null => true,
        final num n => form.zeroIsUnsaid && n == 0,
        final bool b => form.zeroIsUnsaid && !b,
        _ => false,
      };

  for (final part in form.fields) {
    final known = base == null ? const <_Side>[] : sides(base, part);
    // The time is that of the whole record: a part that still says the same
    // was not written by it. It says it all the same.
    List<_Side> of(RecordVersion v) {
      final list = sides(v, part);
      return known.length == 1 &&
              list.length == 1 &&
              known.single.key == list.single.key
          ? [known.single.by(list.single)]
          : list;
    }

    var (m, t) = (of(mine), of(theirs));
    if (base == null && unsaid(m) != unsaid(t)) {
      // Nobody said it there: the number counts, the other is noted.
      final silent = unsaid(m) ? m : t;
      if (silent.single.map['value'] != null) {
        kept.add(KeptVersion(part, silent.single.map));
      }
      if (identical(silent, m)) {
        m = t;
      } else {
        t = m;
      }
    } else if (base == null && unsaid(m) && m.single.map['value'] == null) {
      m = t;
    } else if (base == null && unsaid(t) && t.single.map['value'] == null) {
      t = m;
    }
    final (result, lostHere) = _weigh(
      known,
      base == null ? const {} : knownOf(base),
      m,
      t,
      sides(all.$1, part),
      sides(all.$2, part),
    );
    kept.addAll([for (final s in lostHere) KeptVersion(part, s.map)]);
    final Object? value;
    if (result.length == 1) {
      value = result.single.map['value'];
    } else {
      final before = theirs.open[part] ?? base?.open[part];
      value = twins
          ? null
          : before == null
          ? base?.payload[part]
          : before.base;
      open[part] = OpenChoice(
        base: value,
        sides: [for (final s in result) s.map],
      );
    }
    if (value != null) payload[part] = value;
  }
  return (
    frame.copyWith(
      kindVersion: mine.kindVersion > theirs.kindVersion
          ? mine.kindVersion
          : theirs.kindVersion,
      payload: payload,
      open: open,
    ),
    kept,
  );
}

(RecordVersion, List<KeptVersion>) _mergeSet(
  RecordSyncForm form,
  RecordVersion? base,
  RecordVersion mine,
  RecordVersion theirs,
  bool twins,
) {
  final joined = <String, Object?>{};
  for (final field in form.fields) {
    final b = _listOf(base?.payload[field]);
    final m = _listOf(mine.payload[field]);
    final t = _listOf(theirs.payload[field]);
    if (b == null || m == null || t == null) {
      return _later(form, base, mine, theirs, twins);
    }
    Set<String> texts(List<Object?> l) => {for (final x in l) canonicalText(x)};
    final (known, here, there) = (texts(b), texts(m), texts(t));
    final result = <String, Object?>{
      for (final x in t)
        if (!known.contains(canonicalText(x)) ||
            here.contains(canonicalText(x)))
          canonicalText(x): x,
      for (final x in m)
        if (!known.contains(canonicalText(x)) &&
            !there.contains(canonicalText(x)))
          canonicalText(x): x,
    };
    final sorted = [...result.values]..sort(_bySize);
    joined[field] = sorted.isEmpty && theirs.payload[field] == null
        ? null
        : jsonEncode(sorted);
  }
  RecordVersion rest(RecordVersion v) => _rest(form, v);
  final (frame, kept) = _later(form, base, mine, theirs, twins, of: rest);
  return (
    frame.copyWith(
      payload: {
        ...rest(frame).payload,
        for (final e in joined.entries) e.key: ?e.value,
      },
    ),
    kept,
  );
}

/// The list of numbers or words a set field holds as JSON text; null = not
/// readable as one.
List<Object?>? _listOf(Object? stored) {
  if (stored == null) return const [];
  if (stored is! String) return null;
  try {
    final v = jsonDecode(stored);
    return v is List && v.every((x) => x is int || x is String) ? v : null;
  } on FormatException {
    return null;
  }
}

/// Numbers by size, then words.
int _bySize(Object? a, Object? b) => switch ((a, b)) {
  (final int x, final int y) => x.compareTo(y),
  (int(), _) => -1,
  (_, int()) => 1,
  _ => '$a'.compareTo('$b'),
};
