import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import 'package:lifeos/features/common/state_view.dart';
import 'package:lifeos/features/diagnostics/presentation/diagnostics_provider.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

class DiagnosticsScreen extends ConsumerWidget {
  const DiagnosticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(diagnosticsProvider);
    return LifePageScaffold(
      topBar: const LifeTopBar(leftLabel: 'Ayar · Tanılama'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text('Tanılama',
              style: LifeType.h1(context).copyWith(fontSize: 24)),
          const SizedBox(height: 12),
          Text(
            'Bu dosya teknik bilgiyi ve son log\'ları içerir; sorun giderme için kullanılır.',
            style: LifeType.body(context),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: LifeTokens.accent,
              foregroundColor: LifeTokens.bgPrimary,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: state.isBusy
                ? null
                : () async {
                    final path = await ref
                        .read(diagnosticsProvider.notifier)
                        .exportBundle();
                    if (!context.mounted) return;
                    if (path == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Dışa aktarma başarısız')),
                      );
                      return;
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Tanılama dışa aktarıldı')),
                    );
                  },
            child: Text(state.isBusy ? 'Üretiliyor...' : 'Oluştur ve Dışa Aktar'),
          ),
          if (state.lastPath != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: LifeTokens.bgInset,
                borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                border: Border.all(color: LifeTokens.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Son üretilen',
                    style: LifeType.sectionLabel(context),
                  ),
                  const SizedBox(height: 6),
                  Text(state.lastPath!,
                      style: LifeType.numCaption(context).copyWith(
                        fontSize: 12,
                        color: LifeTokens.inkSecondary,
                      )),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: LifeTokens.inkSecondary,
                      side: const BorderSide(color: LifeTokens.line),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(text: state.lastPath!),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Yol kopyalandı')),
                      );
                    },
                    icon: const Icon(Icons.copy, size: 16),
                    label: const Text('Yolu kopyala'),
                  ),
                ],
              ),
            ),
          ],
          if (state.error != null) ...[
            const SizedBox(height: 8),
            StateView.error(
              title: 'Dışa aktarma başarısız',
              message: state.error!,
            ),
          ],
        ],
      ),
    );
  }
}
