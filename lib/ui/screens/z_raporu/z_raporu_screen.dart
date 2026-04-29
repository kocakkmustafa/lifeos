import 'package:flutter/material.dart';

import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

/// `/z-raporu` — gün-sonu sesli debrief.
class ZRaporuScreen extends StatelessWidget {
  const ZRaporuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Z-Raporu'),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.s5),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Bugünü 5 dakika anlat.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge!
                        .copyWith(fontSize: 24),
                  ),
                  const SizedBox(height: AppSpace.s3),
                  Text(
                    'Verileri ben kendim çıkarayım — sağlık, harcama, çalışma, mood — hepsi tek seferde.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 14, color: t.inkSecondary, height: 1.5),
                  ),
                  const SizedBox(height: AppSpace.s7),
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: t.bgElevated,
                      shape: BoxShape.circle,
                      border: Border.all(color: t.accent, width: 2),
                    ),
                    child: IconButton(
                      icon: Icon(Icons.mic, size: 48, color: t.accent),
                      onPressed: () {},
                    ),
                  ),
                  const SizedBox(height: AppSpace.s5),
                  Wrap(
                    spacing: AppSpace.s2,
                    children: const [
                      AppChip(label: '5 dk'),
                      AppChip(label: '3 dk'),
                      AppChip(label: '1 dk'),
                    ],
                  ),
                  const SizedBox(height: AppSpace.s5),
                  TextButton(
                    onPressed: () {},
                    child: const Text('Yazılı yapmayı tercih ediyorum'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
