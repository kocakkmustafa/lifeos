// LIFE-UX-05c — Düzelt iletişim kutusu: hem onay bekleyen taslakta hem ONAYLI
// belge kaydının sonradan düzeltilmesinde (nehir_ayrinti.dart) kullanılır.
import 'package:flutter/material.dart';

import 'package:lifeos/features/nehir/nehir_b_strings.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_strings.dart';

class NehirDuzeltme {
  const NehirDuzeltme({this.tutar, this.tarih});

  /// Yalnız DEĞİŞTİYSE dolu.
  final double? tutar;
  final DateTime? tarih;
}

class NehirDuzeltDialog extends StatefulWidget {
  const NehirDuzeltDialog({
    super.key,
    required this.tutar,
    required this.tutarDuzenlenebilir,
    required this.baslangicTarih,
    this.sonTarih,
    this.not,
  });
  final double? tutar;
  final bool tutarDuzenlenebilir;
  final DateTime baslangicTarih;

  /// Seçilebilecek son gün; null = 2100. Gerçekleşen kayıtta (fiş) bugün.
  final DateTime? sonTarih;

  /// Kutuda gösterilen bilgi satırı (ör. eski değerin izde kalacağı).
  final String? not;

  @override
  State<NehirDuzeltDialog> createState() => _NehirDuzeltDialogState();
}

class _NehirDuzeltDialogState extends State<NehirDuzeltDialog> {
  late final TextEditingController _tutar = TextEditingController(
    text: widget.tutar == null ? '' : '${widget.tutar}',
  );
  DateTime? _tarih;
  bool _gecersiz = false;

  @override
  void dispose() {
    _tutar.dispose();
    super.dispose();
  }

  DateTime _sinirla(DateTime d) {
    final son = widget.sonTarih;
    return son != null && d.isAfter(son) ? son : d;
  }

  Future<void> _tarihSec() async {
    final p = await showDatePicker(
      context: context,
      initialDate: _tarih ?? _sinirla(widget.baslangicTarih),
      firstDate: DateTime(2000),
      lastDate: widget.sonTarih ?? DateTime(2100),
    );
    if (p != null && mounted) setState(() => _tarih = nehirGunu(p));
  }

  @override
  Widget build(BuildContext context) {
    final b = NehirB.of(context);
    final s = NehirStrings.of(context);
    return AlertDialog(
      title: Text(b.fixTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.tutarDuzenlenebilir)
              TextField(
                key: const ValueKey('nehir-duzelt-tutar'),
                controller: _tutar,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: b.amountField,
                  errorText: _gecersiz ? b.invalidAmount : null,
                ),
              ),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: TextButton.icon(
                key: const ValueKey('nehir-duzelt-tarih'),
                onPressed: _tarihSec,
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(_tarih == null ? b.pickDate : s.dateTitle(_tarih!)),
              ),
            ),
            if (widget.not != null)
              Text(
                widget.not!,
                key: const ValueKey('nehir-duzelt-not'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(b.discard),
        ),
        TextButton(
          key: const ValueKey('nehir-duzelt-kaydet'),
          onPressed: () {
            double? tutar;
            if (widget.tutarDuzenlenebilir) {
              tutar = double.tryParse(_tutar.text.trim().replaceAll(',', '.'));
              if (tutar == null || !tutar.isFinite || tutar <= 0) {
                setState(() => _gecersiz = true);
                return;
              }
              if (tutar == widget.tutar) tutar = null;
            }
            Navigator.of(
              context,
            ).pop(NehirDuzeltme(tutar: tutar, tarih: _tarih));
          },
          child: Text(b.save),
        ),
      ],
    );
  }
}
