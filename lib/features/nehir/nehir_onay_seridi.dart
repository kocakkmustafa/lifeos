// LIFE-UX-04 adım B — Anlat çubuğu, onay şeridi ("Algılandı"), düzeltme
// penceresi ve Alanlar geçidi. Yerel; AI/ağ yok. Renk/marka yeni değildir.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/nehir/nehir_anlat.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_satir_karti.dart';
import 'package:lifeos/features/nehir/nehir_strings.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Tarih her zaman AÇIK yazılır; yoksa "Tarih yok · seç".
String nehirAdayAyrinti(NehirStrings s, CaptureCandidate c) {
  final tarih = c.date == null
      ? s.dateMissing
      : '${s.dateLabel}: ${s.dateTitle(c.date!)}';
  final tutar = c.amount == null
      ? null
      : '${s.amountLabel}: ${c.amount}${c.unit == null ? '' : ' ${c.unit}'}';
  return [s.kindNames[c.kind.index], ?tutar, tarih].join(' · ');
}

class NehirAnlatCubugu extends ConsumerStatefulWidget {
  const NehirAnlatCubugu({super.key, required this.strings});
  final NehirStrings strings;

  @override
  ConsumerState<NehirAnlatCubugu> createState() => _AnlatCubuguDurumu();
}

class _AnlatCubuguDurumu extends ConsumerState<NehirAnlatCubugu> {
  final _ctrl = TextEditingController();
  bool _anlasilmadi = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _gonder() {
    final n = ref.read(nehirBekleyenProvider.notifier).anlat(_ctrl.text);
    setState(() => _anlasilmadi = _ctrl.text.trim().isNotEmpty && n == 0);
    if (n > 0) _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final p = LifePalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: LifeTokens.space2,
        vertical: LifeTokens.space1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const ValueKey('nehir-anlat-alan'),
                  controller: _ctrl,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _gonder(),
                  decoration: InputDecoration(
                    hintText: s.askHint,
                    isDense: true,
                    border: InputBorder.none,
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
                child: TextButton(
                  key: const ValueKey('nehir-anlat-gonder'),
                  onPressed: _gonder,
                  child: Text(s.askButton),
                ),
              ),
            ],
          ),
          if (_anlasilmadi)
            Semantics(
              liveRegion: true,
              child: Text(
                s.askNothing,
                key: const ValueKey('nehir-anlat-bos'),
                style: LifeType.caption(
                  context,
                ).copyWith(color: p.inkSecondary),
              ),
            ),
        ],
      ),
    );
  }
}

/// Bekleyen adaylar; boşsa hiçbir şey çizmez. Algılandı ≠ gerçekleşen.
class NehirOnaySeridi extends ConsumerWidget {
  const NehirOnaySeridi({super.key, required this.strings});
  final NehirStrings strings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bekleyen = ref.watch(nehirBekleyenProvider);
    if (bekleyen.isEmpty) return const SizedBox.shrink();
    final p = LifePalette.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .4,
      ),
      child: ListView(
        key: const ValueKey('nehir-onay-seridi'),
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(horizontal: LifeTokens.space4),
        children: [
          Text(
            '${strings.detectedTitle} (${bekleyen.length})',
            style: LifeType.sectionLabel(context),
          ),
          Text(
            strings.detectedHint,
            style: LifeType.caption(context).copyWith(color: p.inkSecondary),
          ),
          const SizedBox(height: LifeTokens.space2),
          for (final b in bekleyen)
            _AdayKarti(key: ValueKey('nehir-aday-${b.id}'), b: b, s: strings),
        ],
      ),
    );
  }
}

class _AdayKarti extends ConsumerWidget {
  const _AdayKarti({super.key, required this.b, required this.s});
  final NehirBekleyen b;
  final NehirStrings s;

  Future<void> _duzelt(BuildContext context, WidgetRef ref) async {
    final sonuc = await showDialog<_Duzeltme>(
      context: context,
      builder: (_) => _DuzeltPenceresi(aday: b.aday, s: s),
    );
    if (sonuc == null) return;
    ref
        .read(nehirBekleyenProvider.notifier)
        .duzelt(b.id, tutar: sonuc.tutar, tarih: sonuc.tarih);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = LifePalette.of(context);
    final n = ref.read(nehirBekleyenProvider.notifier);
    final eksik = b.aday.missingFields.isNotEmpty;
    final uyari = switch (b.uyari) {
      NehirUyari.ikiz => s.twinWarn,
      NehirUyari.yazimHatasi => s.writeFailed,
      NehirUyari.yok => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NehirSatirKarti(
          satir: NehirSatir(
            id: 'bekleyen:${b.id}',
            baslik: b.aday.raw.trim(),
            durum: NehirDurum.algilandi,
            kaynak: b.aday.provenance.source,
            ayrinti: nehirAdayAyrinti(s, b.aday),
          ),
          strings: s,
        ),
        if (b.aday.needsReview)
          Text(
            s.needsReview,
            style: LifeType.caption(context).copyWith(color: p.inkSecondary),
          ),
        if (uyari != null)
          Semantics(
            liveRegion: true,
            child: Text(
              uyari,
              key: ValueKey('nehir-aday-uyari-${b.id}'),
              style: LifeType.caption(context).copyWith(color: p.inkPrimary),
            ),
          ),
        Wrap(
          spacing: LifeTokens.space2,
          children: [
            _Dugme(
              key: ValueKey('nehir-onayla-${b.id}'),
              etiket: b.uyari == NehirUyari.ikiz ? s.twinAdd : s.confirm,
              onPressed: eksik
                  ? null
                  : () =>
                        n.onayla(b.id, ikizeRagmen: b.uyari == NehirUyari.ikiz),
            ),
            _Dugme(
              key: ValueKey('nehir-duzelt-${b.id}'),
              etiket: s.edit,
              onPressed: () => _duzelt(context, ref),
            ),
            _Dugme(
              key: ValueKey('nehir-reddet-${b.id}'),
              etiket: s.reject,
              onPressed: () => n.reddet(b.id),
            ),
          ],
        ),
        const SizedBox(height: LifeTokens.space3),
      ],
    );
  }
}

class _Dugme extends StatelessWidget {
  const _Dugme({super.key, required this.etiket, required this.onPressed});
  final String etiket;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
    child: TextButton(onPressed: onPressed, child: Text(etiket)),
  );
}

class _Duzeltme {
  const _Duzeltme({this.tutar, this.tarih});
  final double? tutar;
  final DateTime? tarih;
}

class _DuzeltPenceresi extends StatefulWidget {
  const _DuzeltPenceresi({required this.aday, required this.s});
  final CaptureCandidate aday;
  final NehirStrings s;

  @override
  State<_DuzeltPenceresi> createState() => _DuzeltPenceresiDurumu();
}

class _DuzeltPenceresiDurumu extends State<_DuzeltPenceresi> {
  late final TextEditingController _tutar = TextEditingController(
    text: widget.aday.amount == null ? '' : '${widget.aday.amount}',
  );
  DateTime? _tarih;

  @override
  void dispose() {
    _tutar.dispose();
    super.dispose();
  }

  Future<void> _tarihSec() async {
    final simdi = nehirBugun();
    final d = await showDatePicker(
      context: context,
      initialDate: _tarih ?? widget.aday.date ?? simdi,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _tarih = nehirGunu(d));
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final etkin = _tarih ?? widget.aday.date;
    final tutarVar =
        widget.aday.kind.requiresAmount || widget.aday.amount != null;
    return AlertDialog(
      title: Text(s.editTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (tutarVar)
            TextField(
              key: const ValueKey('nehir-duzelt-tutar'),
              controller: _tutar,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: s.amountLabel),
            ),
          const SizedBox(height: LifeTokens.space2),
          Text(
            etkin == null ? s.dateMissing : s.dateTitle(etkin),
            key: const ValueKey('nehir-duzelt-tarih-metin'),
          ),
          _Dugme(
            key: const ValueKey('nehir-duzelt-tarih'),
            etiket: s.pickDateShort,
            onPressed: _tarihSec,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        TextButton(
          key: const ValueKey('nehir-duzelt-kaydet'),
          onPressed: () {
            final t = double.tryParse(_tutar.text.trim().replaceAll(',', '.'));
            Navigator.of(context).pop(_Duzeltme(tutar: t, tarih: _tarih));
          },
          child: Text(s.save),
        ),
      ],
    );
  }
}

/// Nehir → Alanlar derin katmanı. Mevcut alan ekranları aynen açılır
/// (`push`: geri Nehir'e döner).
class NehirAlanlar extends StatelessWidget {
  const NehirAlanlar({super.key, required this.strings});
  final NehirStrings strings;

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    final alanlar = <(String, String, String)>[
      ('finans', '/finance', strings.areaFinance),
      ('saglik', '/health', strings.areaHealth),
      ('egitim', '/education', strings.areaEducation),
      ('yasam', '/life-dashboard', strings.areaLife),
      ('varlik', '/assets', strings.areaAssets),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(strings.areasTitle, style: LifeType.sectionLabel(context)),
        Wrap(
          spacing: LifeTokens.space2,
          children: [
            for (final (id, rota, ad) in alanlar)
              Semantics(
                button: true,
                label: ad,
                child: ExcludeSemantics(
                  child: ActionChip(
                    key: ValueKey('nehir-alan-$id'),
                    label: Text(ad),
                    side: BorderSide(color: p.line),
                    onPressed: () => context.push(rota),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
