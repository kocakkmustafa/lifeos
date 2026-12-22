import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';

// Dilden bağımsız onay sözcüğü.
const _token = 'RESET';

/// Son adım: kullanıcı sözcüğü yazmadan hiçbir şey silinmez. Vazgeçme, geri
/// tuşu, dışarı dokunma ve yanlış sözcük `false` döner.
Future<bool> confirmResetByWord(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => const _TypedConfirmation(),
    ) ??
    false;

class _TypedConfirmation extends StatefulWidget {
  const _TypedConfirmation();

  @override
  State<_TypedConfirmation> createState() => _TypedConfirmationState();
}

class _TypedConfirmationState extends State<_TypedConfirmation> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.sysRecoveryConfirmTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.sysRecoveryTypeToConfirm(_token)),
          TextField(
            controller: _controller,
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
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.sysRecoveryCancel),
        ),
        TextButton(
          // Klavyenin eklediği boşluk sözcüğü bozmaz.
          onPressed: () =>
              Navigator.of(context).pop(_controller.text.trim() == _token),
          child: Text(l10n.sysRecoveryConfirm),
        ),
      ],
    );
  }
}
