import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/routines/widgets/today_routines_section.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/features/brain/presentation/cycle_tracking.dart';
import 'package:lifeos/features/brain/presentation/mood_checkin.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/today` — the heart screen of LifeOS.
///
/// Rewritten 1:1 against `Main Flow.html` → screen-today (Claude Design V2):
///   greeting · italic AI line · ritual strip · 5 domain rows · quick-add
///   chips · mood slider · journal + AI reflection · Z-Raporu CTA.
///
/// Data is still seeded from the design copy while the new shell is
/// validated; the existing daily-summary / ritual providers will be
/// re-wired in once the visual layout is approved.
class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  final List<({String label, bool done})> _rituals = [
    (label: 'Sabah supplement\'ları', done: true),
    (label: '10 dakika meditasyon', done: true),
    (label: '2 litre su', done: false),
    (label: '15 dakika okuma', done: false),
    (label: 'Akşam ilaç', done: false),
  ];

  double _mood = 0.62;
  final _journalCtrl = TextEditingController(
    text:
        'Sabah toplantısı iyi geçti, ama öğleden sonra konsantrasyon zorlaştı. Belki dün yeterince uyumadığım için.',
  );

  @override
  void dispose() {
    _journalCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: const LifeTopBar(
        leftLabel: '29 Nisan · Çarşamba',
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'today'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          _greeting(context),
          const SizedBox(height: LifeTokens.space5),
          const AiCard(
            roleTag: 'KOÇ',
            body:
                '"Dün az uyudun; bugün yoğun kardiyoyu atla, 20 dakika yürüyüş yeterli."',
          ),
          const SizedBox(height: LifeTokens.space6),
          const MoodCheckInCard(),
          const SizedBox(height: LifeTokens.space6),
          // Opt-in olmadıkça kendini gizler (SizedBox.shrink); profil varsa faz
          // kartını, kapı Ayarlar'dan açıldıysa opt-in/formu gösterir.
          const CycleSection(),
          Text('BUGÜNKÜ RİTÜEL', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          ..._ritualList(),
          const SizedBox(height: LifeTokens.space6),
          const TodayRoutinesSection(),
          const SizedBox(height: LifeTokens.space6),
          Text('BUGÜN ALANLARINDA', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _domainRow(
            context,
            domain: LifeDomain.health,
            label: 'Sağlık',
            metrics: const ['7.240 adım', '1.890 kcal', 'uyku 7s 12d'],
            onTap: () => context.push('/health'),
          ),
          _domainRow(
            context,
            domain: LifeDomain.finance,
            label: 'Finans',
            pending: true,
            metrics: const ['+₺420 bugün', 'bütçe %68'],
            metricColors: const [LifeTokens.success, null],
            onTap: () => context.push('/finance'),
          ),
          _domainRow(
            context,
            domain: LifeDomain.education,
            label: 'Eğitim',
            metrics: const ['1 pomodoro', '2 görev bekliyor'],
            metricColors: const [null, LifeTokens.inkTertiary],
            onTap: () => context.push('/education'),
          ),
          _domainRow(
            context,
            domain: LifeDomain.life,
            label: 'Yaşam',
            metrics: const ['hizalama 8/10'],
            onTap: () => context.push('/life-dashboard'),
          ),
          _domainRow(
            context,
            domain: LifeDomain.vehicle,
            label: 'Araç',
            pending: true,
            metrics: const ['92.400 km', 'servis 3 hafta sonra'],
            isLast: true,
            onTap: () => context.push('/vehicle'),
          ),
          const SizedBox(height: LifeTokens.space6),
          Text('HIZLI GİRİŞ', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _quickChips(),
          const SizedBox(height: LifeTokens.space6),
          Text('RUH HALİ', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _moodTrack(),
          const SizedBox(height: LifeTokens.space3),
          Text(
            '"bugün nasıl hissediyorsun?"',
            style: LifeType.aiVoice(context).copyWith(
              fontSize: 14,
              color: LifeTokens.inkSecondary,
            ),
          ),
          const SizedBox(height: LifeTokens.space6),
          Text('GÜNLÜK', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _journal(context),
          const SizedBox(height: LifeTokens.space4),
          const AiCard(
            body:
                '"Bunu okudum. Dünkü yazınla birlikte şu örüntüyü görüyorum: 6 saatten az uyuduğun günlerin %80\'inde \'konsantrasyon\' kelimesini kullanıyorsun."',
          ),
          const SizedBox(height: LifeTokens.space6),
          _zReportCta(context),
        ],
      ),
    );
  }

  // ── Greeting ──────────────────────────────────────────────────────
  Widget _greeting(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Günaydın,\nKaan.', style: LifeType.hero(context)),
              const SizedBox(height: 6),
              Text(
                '15° · hafif bulutlu · İstanbul',
                style: LifeType.caption(context).copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(width: LifeTokens.space3),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: _streakChip(context, days: 12),
        ),
      ],
    );
  }

  Widget _streakChip(BuildContext context, {required int days}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: LifeTokens.line),
        borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: LifeTokens.accent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text('$days gün',
              style: LifeType.caption(context).copyWith(fontSize: 12)),
        ],
      ),
    );
  }

  // ── Ritual list ───────────────────────────────────────────────────
  List<Widget> _ritualList() {
    return [
      for (var i = 0; i < _rituals.length; i++)
        RitualCheckbox(
          label: _rituals[i].label,
          done: _rituals[i].done,
          showTopBorder: true,
          showBottomBorder: i == _rituals.length - 1,
          onChanged: (v) => setState(() => _rituals[i] = (
            label: _rituals[i].label,
            done: v,
          )),
        ),
    ];
  }

  // ── Domain row ────────────────────────────────────────────────────
  Widget _domainRow(
    BuildContext context, {
    required LifeDomain domain,
    required String label,
    required List<String> metrics,
    List<Color?>? metricColors,
    bool pending = false,
    bool isLast = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 22),
        decoration: BoxDecoration(
          border: Border(
            top: const BorderSide(color: LifeTokens.line),
            bottom: isLast
                ? const BorderSide(color: LifeTokens.line)
                : BorderSide.none,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                DomainDot(domain: domain, size: 7),
                const SizedBox(width: 8),
                Text(
                  label.toUpperCase(),
                  style: LifeType.sectionLabel(context),
                ),
                const Spacer(),
                if (pending)
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: LifeTokens.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            _metricsLine(context, metrics, metricColors),
          ],
        ),
      ),
    );
  }

  Widget _metricsLine(
    BuildContext context,
    List<String> metrics,
    List<Color?>? colors,
  ) {
    final parts = <InlineSpan>[];
    for (var i = 0; i < metrics.length; i++) {
      parts.add(
        TextSpan(
          text: metrics[i],
          style: LifeType.numInline(context).copyWith(
            fontSize: 13,
            color: colors != null && i < colors.length && colors[i] != null
                ? colors[i]
                : LifeTokens.inkPrimary,
          ),
        ),
      );
      if (i < metrics.length - 1) {
        parts.add(
          TextSpan(
            text: '  ·  ',
            style: LifeType.caption(context).copyWith(
              color: LifeTokens.inkTertiary,
              fontSize: 13,
            ),
          ),
        );
      }
    }
    return Text.rich(TextSpan(children: parts));
  }

  // ── Quick chips ───────────────────────────────────────────────────
  Widget _quickChips() {
    const items = ['+ kilo', '+ öğün', '+ işlem', '+ pomodoro', '+ ruh hali', '+ km'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: items
            .map(
              (label) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChipAtom(
                  label: label,
                  onTap: () => context.push('/quick-add'),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  // ── Mood track ────────────────────────────────────────────────────
  Widget _moodTrack() {
    return SliderTheme(
      data: SliderThemeData(
        activeTrackColor: LifeTokens.inkPrimary,
        inactiveTrackColor: LifeTokens.bgInset,
        thumbColor: LifeTokens.inkPrimary,
        overlayColor: LifeTokens.inkPrimary.withValues(alpha: 0.1),
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
      ),
      child: Slider(
        value: _mood,
        onChanged: (v) => setState(() => _mood = v),
      ),
    );
  }

  // ── Journal ───────────────────────────────────────────────────────
  Widget _journal(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: LifeTokens.line)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: TextField(
            controller: _journalCtrl,
            maxLines: null,
            minLines: 3,
            decoration: InputDecoration(
              border: InputBorder.none,
              isCollapsed: true,
              contentPadding: EdgeInsets.zero,
              hintText: 'Bugün aklından neler geçiyor?',
              hintStyle: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifeTokens.inkTertiary,
              ),
            ),
            style: LifeType.body(context).copyWith(fontSize: 14, height: 1.6),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: InkWell(
            onTap: () {},
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                'Kaydet →',
                style: LifeType.body(context).copyWith(
                  fontSize: 13,
                  color: LifeTokens.accent,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Z-Raporu CTA ──────────────────────────────────────────────────
  Widget _zReportCta(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: LifeTokens.bgElevated,
        border: Border.all(color: LifeTokens.line),
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bugünü 5 dakika anlat',
                  style: LifeType.h2(context).copyWith(fontSize: 16),
                ),
                const SizedBox(height: 2),
                Text(
                  'Z-Raporu · gün sonu debrief',
                  style: LifeType.caption(context).copyWith(
                    fontSize: 12,
                    color: LifeTokens.inkTertiary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: LifeTokens.space3),
          LifeButton.accent(
            label: 'Başla',
            onPressed: () => context.push('/z-raporu'),
          ),
        ],
      ),
    );
  }
}
