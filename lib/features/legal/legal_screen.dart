import 'package:flutter/material.dart';

import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Gizlilik Politikası + Kullanım Koşulları için ortak ekran.
///
/// İçerik markdown-benzeri yapıya uygun şekilde inline olarak yazıldı —
/// network çağrısı yok, offline'da da çalışır.
class LegalScreen extends StatelessWidget {
  final LegalDoc doc;

  const LegalScreen({super.key, required this.doc});

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: LifeTopBar(leftLabel: doc.title),
      bottomBar: const LifeMainTabs(activeId: 'me'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(doc.title, style: LifeType.h1(context).copyWith(fontSize: 26)),
          const SizedBox(height: 4),
          Text(
            'Son güncelleme: ${doc.lastUpdated}',
            style: LifeType.caption(context),
          ),
          const SizedBox(height: LifeTokens.space5),
          for (final section in doc.sections) ...[
            Text(section.heading.toUpperCase(),
                style: LifeType.sectionLabel(context)),
            const SizedBox(height: 8),
            for (final p in section.paragraphs) ...[
              Text(p, style: LifeType.body(context).copyWith(height: 1.6)),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: LifeTokens.space4),
          ],
          const SizedBox(height: LifeTokens.space5),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: LifeTokens.bgInset,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: LifeTokens.line),
            ),
            child: Text(
              doc.contactNote,
              style: LifeType.caption(context).copyWith(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class LegalDoc {
  final String title;
  final String lastUpdated;
  final List<LegalSection> sections;
  final String contactNote;

  const LegalDoc({
    required this.title,
    required this.lastUpdated,
    required this.sections,
    required this.contactNote,
  });
}

class LegalSection {
  final String heading;
  final List<String> paragraphs;
  const LegalSection({required this.heading, required this.paragraphs});
}

// ════════════════════════════════════════════════════════════════════
// PRIVACY POLICY (KVKK + GDPR uyumlu)
// ════════════════════════════════════════════════════════════════════

const privacyPolicyDoc = LegalDoc(
  title: 'Gizlilik Politikası',
  lastUpdated: '14 Mayıs 2026',
  contactNote:
      'Veri silme, taşıma veya itiraz talepleri için: privacy@yulalab.com — KVKK kapsamında 30 gün içinde yanıtlanır.',
  sections: [
    LegalSection(
      heading: '1. Toplanan veriler',
      paragraphs: [
        'LifeOS, sağlık, finans, eğitim ve yaşam verilerini cihazda işler. '
            'Hesap oluşturursan e-posta ve şifrenin hash\'i Supabase\'de saklanır.',
        'Toplanabilecek veriler:',
        '• Hesap: e-posta, hash\'lenmiş şifre',
        '• Sağlık: uyku, antrenman, beslenme, ilaç, vital kayıtları '
            '(Apple Health/Google Fit\'ten okuduğun veriler dahil)',
        '• Finans: işlem, bütçe, hedef, abonelik kayıtları',
        '• Yaşam: alışkanlık, journal, şükran, vizyon',
        '• Kullanım: oturum süreleri, crash raporları (Sentry, opt-out mümkün)',
        '• AI: tüm AI analizi cihaz üzerinde çalışır — bulut AI bu sürümde '
            'kapalıdır, soruların ve günlüklerin cihazdan çıkmaz',
      ],
    ),
    LegalSection(
      heading: '2. Veri depolama',
      paragraphs: [
        'Tüm sağlık ve finans verilerin cihazda AES-256 ile şifrelenmiş olarak '
            'tutulur (SQLCipher + Hive). Bulut senkronizasyonu opsiyoneldir.',
        'Bulut sync\'i açtığında veriler Supabase (EU sunucuları) üzerinde Row '
            'Level Security politikalarıyla korunur — başka bir kullanıcı '
            'verilerine erişemez.',
      ],
    ),
    LegalSection(
      heading: '3. Üçüncü taraf servisler',
      paragraphs: [
        '• Supabase (auth + sync): EU/Almanya bölgesi, GDPR uyumlu.',
        '• Bulut AI: bu sürümde derleme düzeyinde devre dışı — AI asistan ve '
            'mentor cihaz-içi modelle (Gemma) çalışır.',
        '• Sentry: crash takibi (kişisel veri içermez, opt-out edilebilir).',
        '• Apple App Store / Google Play Billing: abonelik yönetimi.',
        '• Apple Health / Google Fit: sadece sen izin verirsen okunur.',
      ],
    ),
    LegalSection(
      heading: '4. AI veri kullanımı',
      paragraphs: [
        'AI analizi cihaz-içi modelle (Gemma) yapılır; günlüklerin ve soruların '
            'cihazdan çıkmaz. Bulut AI bu sürümde kapalıdır — ileride açılırsa, '
            'veri gönderilmeden önce ayrı ve açık onayın istenir. Verilerin AI '
            'eğitiminde KULLANILMAZ. AI özelliğini tamamen kapatmak için: '
            'Ben → Gizlilik → AI\'yi devre dışı bırak.',
      ],
    ),
    LegalSection(
      heading: '5. KVKK / GDPR hakların',
      paragraphs: [
        'KVKK ve GDPR çerçevesinde şu haklara sahipsin:',
        '• Verilerine erişme ve kopyasını isteme (Ben → Dışa aktar)',
        '• Verilerini düzeltme',
        '• Hesabını ve tüm verilerini silme (Ben → Hesabımı sil)',
        '• İşlemeye itiraz etme',
        '• Verilerini başka servise taşıma (JSON export)',
      ],
    ),
    LegalSection(
      heading: '6. Çocukların gizliliği',
      paragraphs: [
        'LifeOS 13 yaş altı kullanıcılara yönelik değildir. 13-18 yaş arası '
            'kullanım için ebeveyn onayı tavsiye edilir.',
      ],
    ),
    LegalSection(
      heading: '7. Değişiklikler',
      paragraphs: [
        'Bu politika değiştirildiğinde uygulama içi bildirim göndereceğiz. '
            'Önemli değişikliklerde tekrar onay isteyeceğiz.',
      ],
    ),
  ],
);

// ════════════════════════════════════════════════════════════════════
// TERMS OF SERVICE
// ════════════════════════════════════════════════════════════════════

const termsOfServiceDoc = LegalDoc(
  title: 'Kullanım Koşulları',
  lastUpdated: '14 Mayıs 2026',
  contactNote:
      'Hukuki sorular ve şikayetler için: legal@yulalab.com',
  sections: [
    LegalSection(
      heading: '1. Hizmet tanımı',
      paragraphs: [
        'LifeOS, kullanıcının sağlık, finans, eğitim, yaşam ve araç verilerini '
            'tek bir uygulamada takip etmesine yardım eden kişisel yaşam '
            'işletim sistemidir. Bilgi amaçlıdır — tıbbi, finansal veya '
            'hukuki tavsiye DEĞİLDİR.',
      ],
    ),
    LegalSection(
      heading: '2. Hesap sorumluluğu',
      paragraphs: [
        'Hesap güvenliğin senin sorumluluğundadır. Şifrenin gizliliğini sen '
            'korursun. Hesabın izinsiz kullanıldığında en kısa sürede bize '
            'bildirim ver.',
      ],
    ),
    LegalSection(
      heading: '3. Abonelik ve ücretler',
      paragraphs: [
        'LifeOS temel özellikleri ücretsizdir. Plus / Pro abonelikler aylık '
            'veya yıllık ücretlidir.',
        'Abonelik App Store / Google Play hesabından otomatik yenilenir. '
            'Yenilemeden 24 saat önceye kadar iptal etmezsen sonraki dönem '
            'ücretlendirilirsin.',
        'İptal: App Store → Settings → Subscriptions veya Google Play → '
            'Subscriptions üzerinden istediğin zaman iptal edebilirsin.',
      ],
    ),
    LegalSection(
      heading: '4. Yasak kullanımlar',
      paragraphs: [
        'LifeOS\'i şu amaçlarla kullanmak yasaktır:',
        '• Yasa dışı faaliyetler',
        '• Başka kullanıcıların verilerine yetkisiz erişim',
        '• Servisin tersine mühendisliği veya reverse engineering',
        '• Spam, sahte hesap üretimi, otomatik veri çekme (scraping)',
      ],
    ),
    LegalSection(
      heading: '5. Tıbbi/finansal disclaimer',
      paragraphs: [
        'LifeOS\'in sağlık önerileri ve AI içgörüleri sadece bilgi amaçlıdır. '
            'Tıbbi durum için doktorunuza, finansal kararlar için mali '
            'müşavirinize danışın.',
      ],
    ),
    LegalSection(
      heading: '6. Sorumluluk sınırı',
      paragraphs: [
        'LifeOS "olduğu gibi" sunulur. Kesintisiz veya hatasız çalışacağı '
            'garanti edilmez. Veri kaybı, doğrudan veya dolaylı zararlar için '
            'sorumluluk üstlenmiyoruz — düzenli yedek alman önerilir.',
      ],
    ),
    LegalSection(
      heading: '7. Fesih',
      paragraphs: [
        'Bu koşulları ihlal edersen hesabını askıya alma veya kapatma hakkını '
            'saklı tutarız. Sen de istediğin zaman hesabını silebilirsin '
            '(Ben → Hesabımı sil).',
      ],
    ),
    LegalSection(
      heading: '8. Uygulanacak hukuk',
      paragraphs: [
        'Bu koşullar Türkiye Cumhuriyeti hukukuna tabidir. Anlaşmazlıklar '
            'İstanbul mahkemelerinin yetkisindedir.',
      ],
    ),
  ],
);
