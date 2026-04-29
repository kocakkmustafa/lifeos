import 'package:flutter/material.dart';

import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

/// `/journal` — serbest yazım + AI refleksiyon.
class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final TextEditingController _ctl = TextEditingController();
  bool _showReflection = false;

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    final today = DateTime.now();
    final dateLine =
        '${today.day} ${_month(today.month)} ${today.year}';
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Günlük'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                Text(
                  dateLine,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpace.s3),
                TextField(
                  controller: _ctl,
                  maxLines: 12,
                  style: Theme.of(context).textTheme.bodyLarge,
                  decoration: const InputDecoration(
                    hintText: 'Bugün hakkında düşüncelerin…',
                    border: InputBorder.none,
                  ),
                  onChanged: (_) {
                    if (!_showReflection && _ctl.text.length > 30) {
                      setState(() => _showReflection = true);
                    }
                  },
                ),
                if (_showReflection) ...[
                  const SizedBox(height: AppSpace.s5),
                  const SectionHeader('AI Refleksiyon'),
                  const AiLineCard(
                    role: 'Asistan',
                    message:
                        'Bugünki yazını okudum. Dünkü stresinle bağlantısı var — uyku eksikliğin tetiklemiş olabilir.',
                  ),
                ],
                const SizedBox(height: AppSpace.s5),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                      onPressed: () {}, child: const Text('Kaydet')),
                ),
                const SizedBox(height: AppSpace.s5),
                Text('Son girişler',
                    style: AppTypography.label(color: t.inkTertiary)),
                const SizedBox(height: AppSpace.s2),
                MetricRow(label: '21 Nis', value: '8/10', sub: 'huzurlu · etkin'),
                MetricRow(label: '20 Nis', value: '6/10', sub: 'yorgun'),
                MetricRow(label: '19 Nis', value: '9/10', sub: 'odaklanmış'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _month(int m) {
    const names = [
      '', 'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
    ];
    return names[m];
  }
}
