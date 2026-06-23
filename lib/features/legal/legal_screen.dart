import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Hangi hukuki belge gösteriliyor.
enum LegalDocType { privacy, terms }

/// Gizlilik Politikası + Kullanım Koşulları için ortak ekran.
///
/// İçerik [AppLocalizations] üzerinden çözülür — cihaz diline göre TR/EN
/// (ve fallback) metin gösterilir. Network çağrısı yok, offline çalışır.
class LegalScreen extends StatelessWidget {
  final LegalDocType docType;

  const LegalScreen({super.key, required this.docType});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final doc = docType == LegalDocType.privacy
        ? _privacyDoc(l10n)
        : _termsDoc(l10n);
    return LifePageScaffold(
      topBar: LifeTopBar(leftLabel: doc.title),
      bottomBar: const LifeMainTabs(activeId: 'me'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(doc.title, style: LifeType.h1(context).copyWith(fontSize: 26)),
          const SizedBox(height: 4),
          Text(
            l10n.legalLastUpdated(doc.lastUpdated),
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
// PRIVACY POLICY (KVKK + GDPR uyumlu) — localized
// ════════════════════════════════════════════════════════════════════

LegalDoc _privacyDoc(AppLocalizations l10n) => LegalDoc(
      title: l10n.legalPrivacyTitle,
      lastUpdated: l10n.legalPrivacyUpdatedDate,
      contactNote: l10n.legalPrivacyContact,
      sections: [
        LegalSection(
          heading: l10n.legalPrivacyS1Heading,
          paragraphs: [
            l10n.legalPrivacyS1P1,
            l10n.legalPrivacyS1P2,
            l10n.legalPrivacyS1P3,
            l10n.legalPrivacyS1P4,
            l10n.legalPrivacyS1P5,
            l10n.legalPrivacyS1P6,
            l10n.legalPrivacyS1P7,
            l10n.legalPrivacyS1P8,
          ],
        ),
        LegalSection(
          heading: l10n.legalPrivacyS2Heading,
          paragraphs: [
            l10n.legalPrivacyS2P1,
            l10n.legalPrivacyS2P2,
          ],
        ),
        LegalSection(
          heading: l10n.legalPrivacyS3Heading,
          paragraphs: [
            l10n.legalPrivacyS3P1,
            l10n.legalPrivacyS3P2,
            l10n.legalPrivacyS3P3,
            l10n.legalPrivacyS3P4,
            l10n.legalPrivacyS3P5,
          ],
        ),
        LegalSection(
          heading: l10n.legalPrivacyS4Heading,
          paragraphs: [l10n.legalPrivacyS4P1],
        ),
        LegalSection(
          heading: l10n.legalPrivacyS5Heading,
          paragraphs: [
            l10n.legalPrivacyS5P1,
            l10n.legalPrivacyS5P2,
            l10n.legalPrivacyS5P3,
            l10n.legalPrivacyS5P4,
            l10n.legalPrivacyS5P5,
            l10n.legalPrivacyS5P6,
          ],
        ),
        LegalSection(
          heading: l10n.legalPrivacyS6Heading,
          paragraphs: [l10n.legalPrivacyS6P1],
        ),
        LegalSection(
          heading: l10n.legalPrivacyS7Heading,
          paragraphs: [l10n.legalPrivacyS7P1],
        ),
      ],
    );

// ════════════════════════════════════════════════════════════════════
// TERMS OF SERVICE — localized
// ════════════════════════════════════════════════════════════════════

LegalDoc _termsDoc(AppLocalizations l10n) => LegalDoc(
      title: l10n.legalTermsTitle,
      lastUpdated: l10n.legalTermsUpdatedDate,
      contactNote: l10n.legalTermsContact,
      sections: [
        LegalSection(
          heading: l10n.legalTermsS1Heading,
          paragraphs: [l10n.legalTermsS1P1],
        ),
        LegalSection(
          heading: l10n.legalTermsS2Heading,
          paragraphs: [l10n.legalTermsS2P1],
        ),
        LegalSection(
          heading: l10n.legalTermsS3Heading,
          paragraphs: [
            l10n.legalTermsS3P1,
            l10n.legalTermsS3P2,
            l10n.legalTermsS3P3,
          ],
        ),
        LegalSection(
          heading: l10n.legalTermsS4Heading,
          paragraphs: [
            l10n.legalTermsS4P1,
            l10n.legalTermsS4P2,
            l10n.legalTermsS4P3,
            l10n.legalTermsS4P4,
            l10n.legalTermsS4P5,
          ],
        ),
        LegalSection(
          heading: l10n.legalTermsS5Heading,
          paragraphs: [l10n.legalTermsS5P1],
        ),
        LegalSection(
          heading: l10n.legalTermsS6Heading,
          paragraphs: [l10n.legalTermsS6P1],
        ),
        LegalSection(
          heading: l10n.legalTermsS7Heading,
          paragraphs: [l10n.legalTermsS7P1],
        ),
        LegalSection(
          heading: l10n.legalTermsS8Heading,
          paragraphs: [l10n.legalTermsS8P1],
        ),
      ],
    );
