//
//  LifeOSTodayWidget.swift
//  LifeOSWidget
//
//  v2 L9.1 — "LifeOSWidget" Widget Extension target'ının kaynak dosyası
//  (target 2026-07-24'te xcodeproj gem'iyle programatik kuruldu; tarihsel
//  kurulum senaryosu: ventures/lifeos/workspace/IOS-WIDGET-ORTAK-OTURUM.md).
//  Minimum iOS 17 (containerBackground); Runner minimumu 16 kalır —
//  16'da uygulama çalışır, yalnız widget galeriye düşmez.
//
//  Veri kaynağı: Flutter tarafı `home_widget` paketiyle App Group üzerinden
//  paylaşılan UserDefaults'a `summary` (örn. "Bugün 3/5 rutin") ve `date`
//  (örn. "24.07") yazar — bkz. lib/core/services/home_widget_service.dart.
//  Metin hesaplama/lokalize üretimi HEP Dart tarafında
//  (lib/domain/compute/widget_summary.dart); bu dosya yalnız okuyup gösterir.
//
//  App Group kimliği Android tarafındaki `home_widget` varsayılan deseniyle
//  aynı isimlendirme kuralına uyar: "group.<bundle id>".
//

import SwiftUI
import WidgetKit

/// Ortak oturumda Runner + LifeOSWidget target'larının ikisine de eklenecek
/// App Group kimliği. Xcode'da capability eklendiğinde bu string birebir
/// eşleşmeli (bkz. IOS-WIDGET-ORTAK-OTURUM.md Adım 2).
private let lifeOSWidgetGroupId = "group.com.mustafakaankocak.lifeos"

/// `summary` App Group'ta henüz hiç yazılmadıysa (widget uygulama hiç
/// açılmadan ana ekrana eklendiyse) gösterilen yedek metin — cihazın sistem
/// diline göre seçilir, TR-dışı bir cihazda sabit Türkçe göstermemek için.
private func fallbackSummary() -> String {
    let isTurkish = Locale.current.language.languageCode?.identifier == "tr"
    return isTurkish ? "Bugün planlı rutin yok" : "No routines planned today"
}

struct LifeOSTodayEntry: TimelineEntry {
    let date: Date
    let summary: String
    let dateLabel: String
}

struct LifeOSTodayProvider: TimelineProvider {
    func placeholder(in context: Context) -> LifeOSTodayEntry {
        LifeOSTodayEntry(date: Date(), summary: fallbackSummary(), dateLabel: "")
    }

    func getSnapshot(in context: Context, completion: @escaping (LifeOSTodayEntry) -> Void) {
        completion(currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        let timeline = Timeline(entries: [currentEntry()], policy: .atEnd)
        completion(timeline)
    }

    private func currentEntry() -> LifeOSTodayEntry {
        let store = UserDefaults(suiteName: lifeOSWidgetGroupId)
        let summary = store?.string(forKey: "summary") ?? fallbackSummary()
        let dateLabel = store?.string(forKey: "date") ?? ""
        return LifeOSTodayEntry(date: Date(), summary: summary, dateLabel: dateLabel)
    }
}

struct LifeOSTodayWidgetEntryView: View {
    var entry: LifeOSTodayProvider.Entry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("LifeOS")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                Spacer()
                Text(entry.dateLabel)
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.6))
            }
            Text(entry.summary)
                .font(.headline)
                .foregroundColor(Color(red: 0.78, green: 0.42, blue: 0.24)) // terracotta accent
                .lineLimit(2)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        // iOS 17+ (target minimumu): containerBackground zorunlu — düz
        // .background() Xcode 15+/iOS 17 SDK'sında widget galerisinde
        // "Please adopt containerBackground API" hatası üretir. Kenar
        // boşluğunu sistemin içerik marjları sağlar (.padding() yok).
        .containerBackground(for: .widget) {
            Color(red: 0.12, green: 0.12, blue: 0.10) // koyu kart (Android ile tutarlı)
        }
    }
}

struct LifeOSTodayWidget: Widget {
    let kind: String = "LifeOSTodayWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LifeOSTodayProvider()) { entry in
            LifeOSTodayWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("LifeOS Bugün")
        .description("Bugünün rutin özetini ana ekranda gösterir.")
        .supportedFamilies([.systemSmall])
    }
}

struct LifeOSTodayWidget_Previews: PreviewProvider {
    static var previews: some View {
        LifeOSTodayWidgetEntryView(
            entry: LifeOSTodayEntry(date: Date(), summary: "Bugün 3/5 rutin", dateLabel: "24.07")
        )
        .previewContext(WidgetPreviewContext(family: .systemSmall))
    }
}
