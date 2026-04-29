import 'package:flutter/material.dart';

import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

/// `/analytics` — three AI-generated cross-domain insights, plus chips.
/// No correlation matrix — narrative-first.
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final Set<String> _activeDomains = {'health', 'finance', 'education', 'life', 'vehicle'};

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'İçgörü'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                Text(
                  'Bu ayın bulguları',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpace.s4),
                _InsightCard(
                  body:
                      'Son 30 günde 7+ saat uyuduğun günlerde odak süresi ortalama %34 daha uzun.',
                  domain: 'health',
                ),
                const SizedBox(height: AppSpace.s3),
                _InsightCard(
                  body:
                      'Stresli günlerde günlük harcama ortalaması %28 daha yüksek (Pearson r=0.51).',
                  domain: 'finance',
                ),
                const SizedBox(height: AppSpace.s3),
                _InsightCard(
                  body:
                      'Pazartesi sabahları pomodoro verimliliği hafta ortalamasının %18 üzerinde.',
                  domain: 'education',
                ),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Filtreler'),
                Wrap(
                  spacing: AppSpace.s2,
                  runSpacing: AppSpace.s2,
                  children: ['health', 'finance', 'education', 'life', 'vehicle']
                      .map((d) => AppChip(
                            label: _domainLabel(d),
                            active: _activeDomains.contains(d),
                            onTap: () => setState(() {
                              _activeDomains.contains(d)
                                  ? _activeDomains.remove(d)
                                  : _activeDomains.add(d);
                            }),
                          ))
                      .toList(),
                ),
                const SizedBox(height: AppSpace.s5),
                TextButton(
                  onPressed: () {},
                  child: const Text('Daha fazla bulgu →'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _domainLabel(String d) {
    switch (d) {
      case 'health':
        return 'Sağlık';
      case 'finance':
        return 'Finans';
      case 'education':
        return 'Eğitim';
      case 'life':
        return 'Yaşam';
      case 'vehicle':
        return 'Araç';
      default:
        return d;
    }
  }
}

class _InsightCard extends StatelessWidget {
  final String body;
  final String domain;
  const _InsightCard({required this.body, required this.domain});

  @override
  Widget build(BuildContext context) {
    return AiLineCard(
      message: body,
      accent: context.lifeos.domainColor(domain),
    );
  }
}
