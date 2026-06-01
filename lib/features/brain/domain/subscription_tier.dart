/// Abonelik katmanları + özellik kapısı (gating).
///
/// Vizyon: **1 ay ücretsiz deneme (tüm alanlar)** → sonra 3 plan: Free / Orta /
/// Tam. Bu dosya GATING MEKANİZMASIDIR; aşağıdaki matris makul bir VARSAYILANDIR
/// ve ürün kararıyla rahatça ayarlanır (IAP satın-alma akışı + UI ayrı adım,
/// store config gerektirir).
library;

enum SubscriptionTier { free, mid, full }

/// Kapı altındaki beyin/uygulama yetenekleri.
enum AppCapability {
  /// Birden fazla yaşam alanı (Free tek alan).
  multiDomain,

  /// On-device AI beyni (Gemma öneri/analiz).
  aiBrain,

  /// Alanlar-arası içgörü (korelasyon motoru).
  crossDomainInsight,

  /// Sesli Z-rapor + transkripsiyon.
  voiceZReport,

  /// Yemek fotoğrafı analizi.
  photoAnalysis,

  /// Dış public veri (fiyat/haber/hava).
  externalData,

  /// Sınırsız geçmiş (Free son N gün).
  unlimitedHistory,
}

/// Katman → açık yetenekler. AYARLANABİLİR (ürün kararı).
const Map<SubscriptionTier, Set<AppCapability>> _tierCapabilities = {
  SubscriptionTier.free: {
    // Free: tek alan + temel takip; AI/içgörü/dış-veri kapalı.
    AppCapability.voiceZReport,
  },
  SubscriptionTier.mid: {
    AppCapability.multiDomain,
    AppCapability.aiBrain,
    AppCapability.crossDomainInsight,
    AppCapability.voiceZReport,
    AppCapability.photoAnalysis,
  },
  SubscriptionTier.full: {
    // Tam: her şey.
    AppCapability.multiDomain,
    AppCapability.aiBrain,
    AppCapability.crossDomainInsight,
    AppCapability.voiceZReport,
    AppCapability.photoAnalysis,
    AppCapability.externalData,
    AppCapability.unlimitedHistory,
  },
};

/// Free katmanında izin verilen alan sayısı.
const int kFreeDomainLimit = 1;

/// Free katmanında saklanan geçmiş (gün).
const int kFreeHistoryDays = 30;

abstract final class TierPolicy {
  /// Bir yeteneğe izin var mı? **1-ay deneme** ([inTrial]) sırasında HER ŞEY açık.
  static bool allows(
    SubscriptionTier tier,
    AppCapability cap, {
    bool inTrial = false,
  }) {
    if (inTrial) return true;
    return _tierCapabilities[tier]!.contains(cap);
  }

  /// İzin verilen maksimum alan sayısı (Free sınırlı; Orta/Tam sınırsız).
  static int maxDomains(SubscriptionTier tier, {bool inTrial = false}) {
    if (inTrial || tier != SubscriptionTier.free) return 1 << 30; // sınırsız
    return kFreeDomainLimit;
  }

  /// Saklanan geçmiş gün sayısı (Free sınırlı).
  static int historyDays(SubscriptionTier tier, {bool inTrial = false}) {
    if (inTrial || tier != SubscriptionTier.free) return 1 << 30;
    return kFreeHistoryDays;
  }
}
