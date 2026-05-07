import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';

/// Current disclaimer version. Bump when wording materially changes so
/// returning users see and acknowledge the new text.
const int kMedicalDisclaimerVersion = 1;

/// `/disclaimer` — Medical, financial and educational disclaimer that the
/// user must explicitly acknowledge before continuing into the app.
///
/// LifeOS surfaces health scores (cardiometabolic, longevity), lab
/// reference ranges and finance/education guidance that look authoritative
/// but are informational only. Apple's review process is strict about
/// health and finance apps; making this consent visible and persisted
/// reduces rejection risk.
class MedicalDisclaimerScreen extends StatefulWidget {
  const MedicalDisclaimerScreen({super.key});

  @override
  State<MedicalDisclaimerScreen> createState() =>
      _MedicalDisclaimerScreenState();
}

class _MedicalDisclaimerScreenState extends State<MedicalDisclaimerScreen> {
  bool _agreed = false;

  Future<void> _accept() async {
    final meta = HiveService.readAppMeta() ?? {};
    await HiveService.writeAppMeta({
      ...meta,
      'medicalDisclaimerVersion': kMedicalDisclaimerVersion,
      'medicalDisclaimerAcceptedAt': DateTime.now().toIso8601String(),
    });
    if (mounted) context.go('/today');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.s5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpace.s4),
              Text('Önemli bilgi',
                  style: AppTypography.label(color: t.inkTertiary)),
              const SizedBox(height: AppSpace.s2),
              Text(
                'LifeOS bir tıbbi cihaz değildir',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpace.s5),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Section(
                        title: 'Sağlık verileri',
                        body:
                            'LifeOS; readiness, biyolojik yaş, kardiyometabolik '
                            'skor, lab referans aralıkları ve diğer sağlık '
                            'göstergeleri için bilimsel literatürden alınmış '
                            'kanıt-temelli formüller kullanır. Bu içerikler '
                            'yalnızca bilgilendirme amaçlıdır — tıbbi tanı, '
                            'tedavi veya hekim konsültasyonu yerine geçmez. '
                            'Endişe verici bulgu için doktoruna başvur.',
                      ),
                      _Section(
                        title: 'Lab sonuçları',
                        body:
                            'Kan tahlili sonuçlarını kaydetme ve referans '
                            'aralıklarına göre durum yorumu (Normal/Yüksek vb.) '
                            'gösterilir. Bu yorumlar tek tek değerler için '
                            'genel kılavuzlardan türetilmiştir; kişisel klinik '
                            'tablo, ilaç kullanımı ve eşlik eden hastalıkları '
                            'kapsamaz. Karar verme aracı değil, takip aracıdır.',
                      ),
                      _Section(
                        title: 'Finans verileri',
                        body:
                            'Bütçe, portföy izleme, FIRE/SWR hesaplamaları ve '
                            'borç kapatma planları sunulur. Bu içerik yatırım '
                            'tavsiyesi değil, finansal okuryazarlık aracıdır. '
                            'Yatırım kararları için lisanslı bir danışmana '
                            'başvurmalısın.',
                      ),
                      _Section(
                        title: 'Acil durumlar',
                        body:
                            'Ciddi semptom (göğüs ağrısı, intihar düşüncesi, '
                            'akut yaralanma) yaşıyorsan LifeOS\'u kapat ve '
                            'derhal 112\'yi ara veya en yakın acil servise '
                            'git. Uygulama acil yardım hattı değildir.',
                      ),
                      _Section(
                        title: 'Veri saklama',
                        body:
                            'Tüm verilerin cihazında şifreli olarak saklanır. '
                            'Bulut senkronizasyonu opsiyoneldir, sen '
                            'açmadığın sürece veri cihazından çıkmaz. '
                            'Detaylar için Gizlilik Politikası → Ayarlar.',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.s4),
              CheckboxListTile(
                value: _agreed,
                onChanged: (v) => setState(() => _agreed = v ?? false),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  'Yukarıdaki bilgilendirmeyi okudum ve anladım. LifeOS\'u '
                  'tıbbi/finansal tanı veya tedavi aracı olarak '
                  'kullanmayacağım.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: AppSpace.s2),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _agreed ? _accept : null,
                  child: const Text('Onaylıyorum, devam et'),
                ),
              ),
              const SizedBox(height: AppSpace.s2),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;
  const _Section({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: t.inkPrimary)),
          const SizedBox(height: 4),
          Text(body,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: t.inkSecondary)),
        ],
      ),
    );
  }
}

/// Returns true if the user has accepted the current disclaimer version.
/// The router uses this to decide whether to redirect to `/disclaimer`.
bool isMedicalDisclaimerAccepted() {
  final meta = HiveService.readAppMeta();
  if (meta == null) return false;
  final accepted = meta['medicalDisclaimerVersion'];
  if (accepted is int) return accepted >= kMedicalDisclaimerVersion;
  return false;
}
