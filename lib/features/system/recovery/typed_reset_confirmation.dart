import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';

/// Son adım: kullanıcı sözcüğü aynen yazmadan hiçbir şey silinmez. Vazgeçme,
/// geri tuşu, dışarı dokunma ve yanlış sözcük `false` döner.
Future<bool> confirmResetByWord(BuildContext context) async {
  // Dilden bağımsız onay sözcüğü.
  const token = 'RESET';
  final l10n = AppLocalizations.of(context)!;
  final typed = await showDialog<String>(
    context: context,
    builder: (ctx) {
      final controller = TextEditingController();
      return AlertDialog(
        scrollable: true,
        title: Text(l10n.sysRecoveryConfirmTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.sysRecoveryTypeToConfirm(token)),
            TextField(
              controller: controller,
              autofocus: true,
              // Sözcük büyük harf ister; klavye onu düzeltmesin, önermesin.
              textCapitalization: TextCapitalization.characters,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: l10n.sysRecoveryConfirmTitle,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.sysRecoveryCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: Text(l10n.sysRecoveryConfirm),
          ),
        ],
      );
    },
  );
  return typed == token;
}
