import 'package:lifeos/features/brain/domain/cell.dart';

/// Hızlı kayıtla değişen ruh hâli hücresi eski hâlini burada taşır: geri alma
/// eskisini geri getirir (gün başına tek hücre vardır).
const kReplacedMood = 'replaced';

const _userText = ['note', 'gratitude', 'factors'];

/// [data]'ya [old] hücresinin eski hâlini ekler.
Map<String, Object?> moodDataReplacing(Cell? old, Map<String, Object?> data) =>
    old == null
    ? data
    : {
        ...data,
        kReplacedMood: <String, Object?>{
          'recordedAt': old.recordedAt.millisecondsSinceEpoch,
          'data': old.data,
        },
      };

/// L2-040 — the capture key a quick-capture mood was written with.
const kMoodCaptureKey = 'capture_key';

/// The cell's data key naming the source row it was written from.
const kMoodSourceRef = 'sourceRef';

/// L2-080 — how the key of the write begins that deletes the mood [cellId]
/// (`mood:<yyyy-MM-dd>`) because the person does not want the one of a file.
/// While that write stands, the import leaves the day out.
String fileMoodGone(String cellId) => 'file-$cellId-gone-';

/// The cell's data key naming the chat's record it was written as.
const kMoodSaidRecord = 'story_record';

/// True when [c] or a mood it replaced was written by the capture [key].
bool moodCarriesCapture(Cell c, String key) {
  for (Cell? m = c; m != null; m = replacedMood(m)) {
    if (m.data[kMoodCaptureKey] == key) return true;
  }
  return false;
}

/// [c]'den önceki ruh hâli; yoksa (ya da okunamıyorsa) null.
Cell? replacedMood(Cell c) {
  final r = c.data[kReplacedMood];
  if (r is! Map) return null;
  final data = r['data'];
  final at = r['recordedAt'];
  if (data is! Map || at is! num) return null;
  return Cell(
    id: c.id,
    family: c.family,
    domain: c.domain,
    kind: c.kind,
    label: c.label,
    occurredAt: c.occurredAt,
    recordedAt: DateTime.fromMillisecondsSinceEpoch(at.toInt()),
    provenance: c.provenance,
    confidence: c.confidence,
    data: {for (final e in data.entries) '${e.key}': e.value},
  );
}

enum MoodUndo {
  /// Silinecek kayıt bu hücrede yok.
  notFound,

  /// Kullanıcının notu, şükrü ya da faktörü de giderdi: dokunulmaz.
  userText,

  done,
}

/// [ours] kaydını [c]'den çıkarır. `done` ve `cell == null`: hücre silinir;
/// `cell` dolu: yerine yazılır (eski ruh hâli geri gelir). Silinen kayıt daha
/// yeni bir kaydın ALTINDAYSA yalnız iz çıkar: sonradan geri dirilmez.
({MoodUndo state, Cell? cell}) undoMood(Cell c, bool Function(Cell) ours) {
  final before = replacedMood(c);
  if (ours(c)) {
    for (final k in _userText) {
      if (_filled(c.data[k]) && '${c.data[k]}' != '${before?.data[k]}') {
        return (state: MoodUndo.userText, cell: null);
      }
    }
    return (state: MoodUndo.done, cell: before);
  }
  if (before == null) return (state: MoodUndo.notFound, cell: null);
  final r = undoMood(before, ours);
  if (r.state != MoodUndo.done) return r;
  final data = {...c.data}..remove(kReplacedMood);
  return (
    state: MoodUndo.done,
    cell: c.copyWith(data: moodDataReplacing(r.cell, data)),
  );
}

bool _filled(Object? v) =>
    v is String ? v.trim().isNotEmpty : v is List && v.isNotEmpty;
