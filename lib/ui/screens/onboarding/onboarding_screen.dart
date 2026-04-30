import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';

/// `/onboarding` — 5+1 step wizard. Each page is single-question, single-answer.
/// Persists completion flag to Hive so the router guard doesn't bounce
/// returning users back here.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pc = PageController();
  int _step = 0;
  static const _total = 6;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (_step < _total - 1) {
      _pc.nextPage(
        duration: AppMotion.medium,
        curve: AppMotion.easeOut,
      );
    } else {
      // Final step — persist completion so the router redirect doesn't push
      // the user back into the wizard on relaunch.
      await HiveService.writeOnboardingCompleted(true);
      if (mounted) context.go('/today');
    }
  }

  Future<void> _skip() async {
    // "Şimdilik geç" — soft exit. Router's `finish_later` mode lets /today
    // render with a banner instead of forcing the wizard back open.
    await HiveService.writeOnboardingExitMode('finish_later');
    if (mounted) context.go('/today');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            // Top progress
            Padding(
              padding: const EdgeInsets.all(AppSpace.s5),
              child: Row(
                children: List.generate(_total, (i) {
                  final filled = i <= _step;
                  return Expanded(
                    child: Container(
                      height: 3,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: filled ? t.accent : t.bgInset,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                }),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pc,
                onPageChanged: (i) => setState(() => _step = i),
                physics: const NeverScrollableScrollPhysics(),
                children: const [
                  _OnbPage(
                    title: 'Hayatın bir defteri olsun.',
                    body:
                        'Sağlık, finans, eğitim, yaşam ve araç. Beş alanı tek defterde tut.',
                  ),
                  _OnbPage(
                    title: 'Senin verin, senin cihazın.',
                    body:
                        'Veriler varsayılan olarak cihazda AES-256 ile şifrelenir. Cloud sync isteğin üzerine.',
                  ),
                  _OnbPage(
                    title: 'AI yardımcın değil, senin.',
                    body:
                        'AI cümleleri yalnızca onayınla üretilir. İstemezsen kapatırsın.',
                  ),
                  _OnbPage(
                    title: 'Sağlık verilerine izin?',
                    body:
                        'HealthKit / Health Connect üzerinden adım, kalp atışı, uyku okumak için izin gerekiyor. İstediğin zaman kapatabilirsin.',
                    cta: 'İzin ver',
                  ),
                  _OnbPage(
                    title: 'Bildirimler?',
                    body:
                        'Z-Raporu hatırlatıcısı, ilaç saatleri, bütçe uyarıları. Kapalıyken sadece kullanıcının açık tetiklediği görevler işler.',
                    cta: 'İzin ver',
                  ),
                  _OnbPage(
                    title: 'Hazırsın.',
                    body: 'İlk girdiyi yapmak için Bugün ekranına bırakıyoruz.',
                  ),
                ],
              ),
            ),
            // Bottom CTAs
            Padding(
              padding: const EdgeInsets.all(AppSpace.s5),
              child: Row(
                children: [
                  TextButton(
                    onPressed: _skip,
                    child: const Text('Şimdilik geç'),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _next,
                    child: Text(_step == _total - 1 ? 'Başla' : 'İleri'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnbPage extends StatelessWidget {
  final String title;
  final String body;
  final String? cta;
  const _OnbPage({required this.title, required this.body, this.cta});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s7),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: AppSpace.s4),
            Text(
              body,
              style: TextStyle(
                  fontSize: 16, height: 1.5, color: t.inkSecondary),
            ),
            if (cta != null) ...[
              const SizedBox(height: AppSpace.s5),
              OutlinedButton.icon(
                icon: const Icon(Icons.check_circle_outline),
                label: Text(cta!),
                onPressed: () {},
              ),
            ],
          ],
        ),
      ),
    );
  }
}
