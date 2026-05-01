import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';

/// `/health/stress/pss10` — Perceived Stress Scale 10-question survey.
class Pss10Screen extends StatefulWidget {
  const Pss10Screen({super.key});

  @override
  State<Pss10Screen> createState() => _Pss10ScreenState();
}

class _Pss10ScreenState extends State<Pss10Screen> {
  static const _questions = [
    'Son ay boyunca beklenmedik bir şey olduğu için ne sıklıkla üzüldün?',
    'Hayatındaki önemli şeyleri kontrol edemediğini ne sıklıkla hissettin?',
    'Kendini ne sıklıkla gergin ya da stresli hissettin?',
    'Kişisel sorunlarını ele alma yeteneğine ne sıklıkla güvendin?',
    'İşlerin yolunda gittiğini ne sıklıkla hissettin?',
    'Yapman gereken her şeyle başa çıkamayacağını ne sıklıkla buldun?',
    'Hayatındaki rahatsızlıkları kontrol edebildiğini ne sıklıkla hissettin?',
    'Üst seviyede olduğunu ne sıklıkla hissettin?',
    'Kontrolün dışında olan şeylere ne sıklıkla kızdın?',
    'Aşamayacağın kadar zorlukların biriktiğini ne sıklıkla hissettin?',
  ];
  static const _options = [
    ('Hiç', 0),
    ('Neredeyse hiç', 1),
    ('Bazen', 2),
    ('Sık sık', 3),
    ('Çok sık', 4),
  ];

  int _index = 0;
  final List<int?> _answers = List.filled(10, null);

  void _select(int score) {
    setState(() {
      _answers[_index] = score;
    });
  }

  void _next() {
    if (_index < _questions.length - 1) {
      setState(() => _index++);
    } else {
      _showResult();
    }
  }

  void _showResult() {
    // Reverse-coded: questions 4, 5, 7, 8 (indexes 3, 4, 6, 7)
    int total = 0;
    for (var i = 0; i < _answers.length; i++) {
      final v = _answers[i] ?? 0;
      if ([3, 4, 6, 7].contains(i)) {
        total += 4 - v;
      } else {
        total += v;
      }
    }
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('PSS-10 Sonuç'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(total.toString(),
                style: Theme.of(context)
                    .textTheme
                    .displayLarge!
                    .copyWith(fontSize: 56)),
            Text(_label(total)),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => context.go('/health'),
              child: const Text('Kaydet ve kapat')),
        ],
      ),
    );
  }

  String _label(int score) {
    if (score < 14) return 'düşük stres';
    if (score < 27) return 'orta stres';
    return 'yüksek stres';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    final progress = (_index + 1) / _questions.length;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Kapat',
          onPressed: () => context.pop(),
        ),
        title: Text('PSS-10 · ${_index + 1}/${_questions.length}'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(
              value: progress,
              backgroundColor: t.bgInset,
              color: t.accent,
              minHeight: 3,
            ),
            const SizedBox(height: AppSpace.s5),
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpace.s5),
              child: Text(
                _questions[_index],
                style: Theme.of(context)
                    .textTheme
                    .titleLarge!
                    .copyWith(fontSize: 22),
              ),
            ),
            const SizedBox(height: AppSpace.s7),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.s5),
                children: _options.map((o) {
                  final selected = _answers[_index] == o.$2;
                  return Padding(
                    padding:
                        const EdgeInsets.only(bottom: AppSpace.s2),
                    child: InkWell(
                      onTap: () => _select(o.$2),
                      borderRadius: AppRadius.brMd,
                      child: Container(
                        padding: const EdgeInsets.all(AppSpace.s4),
                        decoration: BoxDecoration(
                          color: selected ? t.accentSoft : t.bgElevated,
                          borderRadius: AppRadius.brMd,
                          border: Border.all(
                            color: selected ? t.accent : t.line,
                            width: selected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(o.$1,
                                  style: TextStyle(
                                      fontSize: 15,
                                      color: t.inkPrimary)),
                            ),
                            if (selected)
                              Icon(Icons.check, color: t.accent),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpace.s5),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed:
                      _answers[_index] != null ? _next : null,
                  child: Text(_index == _questions.length - 1
                      ? 'Sonucu gör'
                      : 'İleri'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
