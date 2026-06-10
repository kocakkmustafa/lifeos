import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health/bloodwork` — Claude Design V2.
///
/// 1:1 port of `Biology Sub-Screens.html` → screen-blood. Meta caps
/// "SON TAHLİL · 14 ŞUBAT · PANEL 3", hero "Tüm marker'lar.", panel
/// tab nav (3 panels), 9 marker rows with status dot (sage/amber/danger)
/// + Fraunces name + mono ref range + italic etiket + mono value/unit
/// + delta. Bottom chips: +Panel ekle / PDF indir / Doktora paylaş.
class BloodworkScreen extends StatefulWidget {
  const BloodworkScreen({super.key});

  @override
  State<BloodworkScreen> createState() => _BloodworkScreenState();
}

class _BloodworkScreenState extends State<BloodworkScreen> {
  int _panel = 0;
  static const _panels = ['Panel 3 · Şubat', 'Panel 2 · Eylül', 'Panel 1 · Mart'];

  static const _markers = <_Marker>[
    _Marker('D Vitamini (25-OH)', '20 – 50 ng/mL', '"sınırda düşük"', '18', 'ng/mL',
        '−4', _Status.warn, false),
    _Marker('Ferritin', '30 – 400 ng/mL', '"sınırda düşük"', '28', 'ng/mL',
        '−12', _Status.warn, false),
    _Marker('LDL kolesterol', '< 130 mg/dL', '"hafif yüksek"', '142', 'mg/dL',
        '+8', _Status.high, true),
    _Marker('HDL kolesterol', '> 40 mg/dL', '"sağlam"', '58', 'mg/dL', '+3',
        _Status.ok, true),
    _Marker('HbA1c', '< 5.7%', '"normal"', '5.2', '%', '±0', _Status.ok, false),
    _Marker('TSH', '0.4 – 4.5 mIU/L', '"normal"', '2.1', 'mIU/L', '−0.2',
        _Status.ok, false),
    _Marker('B12', '200 – 900 pg/mL', '"sağlam"', '624', 'pg/mL', '+82',
        _Status.ok, true),
    _Marker('CRP', '< 5 mg/L', '"düşük inflamasyon"', '1.2', 'mg/L', '−0.4',
        _Status.ok, false),
    _Marker('Trigliserit', '< 150 mg/dL', '"sağlam"', '98', 'mg/dL', '−2',
        _Status.ok, false),
  ];

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.healthBloodworkTopBarLabel,
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(AppLocalizations.of(context)!.healthLastBloodworkMeta,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 6),
          Text(AppLocalizations.of(context)!.healthAllMarkersTitle,
              style: LifeType.h1(context).copyWith(fontSize: 24)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.only(left: 14),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(color: LifeTokens.accent, width: 2),
              ),
            ),
            child: Text(
              '"D vitaminin düştü, ferritin de yamuk. İkisi de yenebilir — 6 hafta sonra tekrarlayalım."',
              style: LifeType.aiVoice(context).copyWith(fontSize: 16),
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _panels.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => setState(() => _panel = i),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _panel == i
                        ? LifeTokens.inkPrimary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _panels[i],
                    style: LifeType.caption(context).copyWith(
                      fontSize: 12,
                      color: _panel == i
                          ? LifeTokens.bgPrimary
                          : LifeTokens.inkSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
              AppLocalizations.of(context)!
                  .healthMarkersOutOfRangeMeta(_markers.length),
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          for (var i = 0; i < _markers.length; i++)
            _markerRow(context, _markers[i], isLast: i == _markers.length - 1),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: LifeTokens.bgPrimary,
                  backgroundColor: LifeTokens.accent,
                  side: const BorderSide(color: LifeTokens.accent),
                  shape: const StadiumBorder(),
                ),
                child: Text(AppLocalizations.of(context)!.healthAddPanelButton),
              ),
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: LifeTokens.inkSecondary,
                  side: const BorderSide(color: LifeTokens.line),
                  shape: const StadiumBorder(),
                ),
                child: Text(AppLocalizations.of(context)!.healthDownloadPdf),
              ),
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: LifeTokens.inkSecondary,
                  side: const BorderSide(color: LifeTokens.line),
                  shape: const StadiumBorder(),
                ),
                child: Text(AppLocalizations.of(context)!.healthShareWithDoctor),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.only(top: 18),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: LifeTokens.line)),
            ),
            child: Text(
              AppLocalizations.of(context)!.healthBloodworkFooterHelp,
              style: LifeType.caption(context).copyWith(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _markerRow(BuildContext context, _Marker m, {required bool isLast}) {
    final dotColor = switch (m.status) {
      _Status.ok => LifeTokens.success,
      _Status.warn => LifeTokens.warning,
      _Status.high => LifeTokens.danger,
    };
    final deltaColor = m.deltaUp ? LifeTokens.success : LifeTokens.inkTertiary;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          top: const BorderSide(color: LifeTokens.line),
          bottom:
              isLast ? const BorderSide(color: LifeTokens.line) : BorderSide.none,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Container(
              width: 9,
              height: 9,
              decoration:
                  BoxDecoration(color: dotColor, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.name,
                    style: LifeType.h2(context).copyWith(fontSize: 15)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(m.ref,
                        style: LifeType.numCaption(context).copyWith(
                          fontSize: 12,
                          color: LifeTokens.inkTertiary,
                        )),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(m.label,
                          style: LifeType.aiVoice(context).copyWith(
                            fontSize: 12,
                            color: LifeTokens.inkTertiary,
                          )),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(m.value,
                      style: LifeType.numInline(context).copyWith(fontSize: 16)),
                  const SizedBox(width: 3),
                  Text(m.unit,
                      style: LifeType.numCaption(context).copyWith(
                        fontSize: 11,
                        color: LifeTokens.inkTertiary,
                      )),
                ],
              ),
              const SizedBox(height: 2),
              Text(m.delta,
                  style: LifeType.numCaption(context).copyWith(
                    fontSize: 11,
                    color: deltaColor,
                  )),
            ],
          ),
        ],
      ),
    );
  }
}

/// Panel detail — for now forwards to the marker list screen.
class BloodworkPanelScreen extends StatelessWidget {
  final String panelId;
  const BloodworkPanelScreen({super.key, required this.panelId});

  @override
  Widget build(BuildContext context) => const BloodworkScreen();
}

enum _Status { ok, warn, high }

class _Marker {
  final String name;
  final String ref;
  final String label;
  final String value;
  final String unit;
  final String delta;
  final _Status status;
  final bool deltaUp;
  const _Marker(
    this.name,
    this.ref,
    this.label,
    this.value,
    this.unit,
    this.delta,
    this.status,
    this.deltaUp,
  );
}
