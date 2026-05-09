import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/storage/hive_service.dart';

/// First-run medical disclaimer modal.
///
/// Gated by [HiveService.readMedicalDisclaimerAccepted]. The router
/// redirect forces this route until the user accepts; acceptance is
/// persisted in the app meta Hive box so it survives cold starts.
class MedicalDisclaimerScreen extends StatefulWidget {
  /// Optional override — when null, the widget persists the accepted flag
  /// to Hive and navigates back to `/home`. Supplied by Settings when we
  /// want to reuse this screen purely as a viewer.
  final VoidCallback? onAccept;

  /// When true, the "Devam et" button is shown as "Kapat" and the accept
  /// persistence is skipped — used from Settings > "Tıbbi Sorumluluk Reddi".
  final bool readOnly;

  const MedicalDisclaimerScreen({
    super.key,
    this.onAccept,
    this.readOnly = false,
  });

  @override
  State<MedicalDisclaimerScreen> createState() =>
      _MedicalDisclaimerScreenState();
}

class _MedicalDisclaimerScreenState extends State<MedicalDisclaimerScreen> {
  bool _accepted = false;

  Future<void> _confirm() async {
    if (widget.readOnly) {
      if (widget.onAccept != null) {
        widget.onAccept!();
      } else if (mounted) {
        Navigator.of(context).maybePop();
      }
      return;
    }
    await HiveService.writeMedicalDisclaimerAccepted(true);
    if (widget.onAccept != null) {
      widget.onAccept!();
      return;
    }
    if (!mounted) return;
    if (GoRouter.maybeOf(context) != null) {
      context.go('/home');
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 48),
              Text(
                'Tıbbi Sorumluluk Reddi',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              const Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    'LifeOS, kişisel sağlık metriklerini takip etmen için tasarlanmış bir araçtır. '
                    'Uygulama; tanı koymak, hastalık tedavi etmek veya tıbbi öneri sunmak için tasarlanmamıştır. '
                    'Uygulamadaki veriler ve içgörüler, bir hekimin yerine geçmez.\n\n'
                    'Sağlığınla ilgili bir kararı yalnızca LifeOS verisine dayanarak alma. '
                    'Herhangi bir semptom, ilaç veya tedavi konusunda mutlaka yetkili bir sağlık uzmanıyla görüş.\n\n'
                    'Acil bir durumda 112\'yi ara.\n\n'
                    'LifeOS kullanımı, bu sorumluluk reddini kabul ettiğin anlamına gelir.',
                  ),
                ),
              ),
              if (!widget.readOnly)
                CheckboxListTile(
                  value: _accepted,
                  onChanged: (v) => setState(() => _accepted = v ?? false),
                  title: const Text('Okudum ve kabul ediyorum'),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed:
                      (widget.readOnly || _accepted) ? _confirm : null,
                  child: Text(widget.readOnly ? 'Kapat' : 'Devam et'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
