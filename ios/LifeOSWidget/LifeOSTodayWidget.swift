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
//  Normal shared summary is produced by Dart. Only the missing-snapshot
//  fallback and gallery metadata below use the widget process's OS language.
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
// OS/widget-process fallback only. An already shared summary is used as-is;
// this fallback does not read a Flutter override or refresh a shared snapshot.
// Match the prepared AppLocale.variantFor policy. This chooses copy only;
// it does not establish recognition capability or refresh a shared snapshot.
private func supportedNativeWidgetTag(_ identifier: String) -> String? {
    let tokens = identifier.replacingOccurrences(of: "_", with: "-")
        .lowercased().split(separator: "-").map(String.init)
    guard let language = tokens.first else { return nil }
    // BCP47 extensions begin with a singleton; do not read their values as script/region.
    let subtags = Array(tokens.dropFirst().prefix { $0.count > 1 })
    if language == "zh" {
        let script = subtags.first { $0.count == 4 && $0.allSatisfy({ $0.isLetter }) }
        let region = subtags.first { ($0.count == 2 && $0.allSatisfy({ $0.isLetter })) ||
            ($0.count == 3 && $0.allSatisfy({ $0.isNumber })) }
        if script == "hant" || (script == nil && ["tw", "hk", "mo"].contains(region ?? "")) {
            return nil
        }
        if let script = script, script != "hans" { return nil }
        return "zh-Hans"
    }
    switch language {
    case "tr": return "tr"
    case "en": return "en"
    case "es": return "es-419"
    case "pt": return "pt-BR"
    case "de": return "de"
    case "fr": return "fr"
    case "ja": return "ja"
    case "ar": return "ar"
    case "it": return "it"
    case "ko": return "ko"
    case "id": return "id"
    case "pl": return "pl"
    case "hi": return "hi"
    default: return nil
    }
}

private func preferredNativeWidgetTag() -> String {
    for identifier in Locale.preferredLanguages {
        if let tag = supportedNativeWidgetTag(identifier) { return tag }
    }
    return "en"
}

private func nativeWidgetCopy() -> (empty: String, name: String, description: String) {
    switch preferredNativeWidgetTag() {
    case "tr":
        return ("Bugün planlı rutin yok", "LifeOS Bugün", "Bugünün rutin özetini ana ekranda gösterir.")
    case "en":
        return ("No routines planned today", "LifeOS Today", "Show today’s routine summary on your Home Screen.")
    case "es-419":
        return ("No hay rutinas planeadas para hoy", "LifeOS Hoy", "Muestra el resumen de tus rutinas de hoy en la pantalla de inicio.")
    case "pt-BR":
        return ("Nenhuma rotina planejada hoje", "LifeOS Hoje", "Mostra o resumo das rotinas de hoje na tela inicial.")
    case "de":
        return ("Heute keine Routinen geplant", "LifeOS Heute", "Zeigt die heutige Routinenübersicht auf dem Home-Bildschirm.")
    case "fr":
        return ("Aucune routine prévue aujourd’hui", "LifeOS Aujourd’hui", "Affiche le résumé des routines du jour sur l’écran d’accueil.")
    case "ja":
        return ("今日のルーティンの予定はありません", "LifeOS 今日", "今日のルーティンの概要をホーム画面に表示します。")
    case "ar":
        return ("لا توجد روتينات مخططة اليوم", "LifeOS اليوم", "يعرض ملخص روتينات اليوم على الشاشة الرئيسية.")
    case "it":
        return ("Nessuna routine prevista oggi", "LifeOS Oggi", "Mostra il riepilogo delle routine di oggi sulla schermata Home.")
    case "ko":
        return ("오늘 계획된 루틴이 없습니다", "LifeOS 오늘", "홈 화면에 오늘의 루틴 요약을 표시합니다.")
    case "id":
        return ("Tidak ada rutinitas direncanakan hari ini", "LifeOS Hari Ini", "Tampilkan ringkasan rutinitas hari ini di Layar Utama Anda.")
    case "pl":
        return ("Na dziś nie zaplanowano rutyn", "LifeOS Dzisiaj", "Wyświetl dzisiejsze podsumowanie rutyn na ekranie początkowym.")
    case "hi":
        return ("आज कोई दिनचर्या तय नहीं है", "LifeOS आज", "होम स्क्रीन पर आज की दिनचर्या का सारांश देखें।")
    case "zh-Hans":
        return ("今天没有计划中的例行事项", "LifeOS 今日", "在主屏幕上显示今天的例行事项摘要。")
    default:
        return ("No routines planned today", "LifeOS Today", "Show today’s routine summary on your Home Screen.")
    }
}

private func fallbackSummary() -> String {
    nativeWidgetCopy().empty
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
        // L2-162: a summary is shown only with the owner tag the app writes
        // beside it; an untagged one (older version, half-cleared store) is
        // never shown, and the app clears another owner's at start.
        let tagged = store?.string(forKey: "owner") != nil
        let summary = tagged ? (store?.string(forKey: "summary") ?? fallbackSummary()) : fallbackSummary()
        let dateLabel = tagged ? (store?.string(forKey: "date") ?? "") : ""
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
        .configurationDisplayName(Text(verbatim: nativeWidgetCopy().name))
        .description(Text(verbatim: nativeWidgetCopy().description))
        .supportedFamilies([.systemSmall])
    }
}

struct LifeOSTodayWidget_Previews: PreviewProvider {
    static var previews: some View {
        LifeOSTodayWidgetEntryView(
            entry: LifeOSTodayEntry(date: Date(), summary: fallbackSummary(), dateLabel: "")
        )
        .previewContext(WidgetPreviewContext(family: .systemSmall))
    }
}

// MARK: - FK7 "Anlat" widget'ı

/// Ana ekranda ve kilit ekranında tek dokunuşla "anlat" kapısı: uygulama
/// Bugün'de açılır ve mikrofon (uygulama kilidi açıkken) başlar. Veri
/// okumaz, göstermez; yalnız bağlantıdır. Hiçbir şey onaysız kaydedilmez.
private let tellCaptureUrl = URL(string: "lifeos://capture?voice=1")!

private func tellWidgetCopy() -> (label: String, name: String, description: String) {
    switch preferredNativeWidgetTag() {
    case "tr": return ("Anlat", "LifeOS Anlat", "Gününü söylemek için LifeOS'u mikrofonla açar.")
    case "es-419": return ("Cuenta", "LifeOS Cuenta", "Abre LifeOS con el micrófono para contar tu día.")
    case "pt-BR": return ("Conte", "LifeOS Conte", "Abre o LifeOS com o microfone para contar o seu dia.")
    case "de": return ("Erzähl", "LifeOS Erzähl", "Öffnet LifeOS mit dem Mikrofon, um deinen Tag zu erzählen.")
    case "fr": return ("Raconte", "LifeOS Raconte", "Ouvre LifeOS avec le micro pour raconter ta journée.")
    case "ja": return ("話す", "LifeOS 話す", "マイクをオンにしてLifeOSを開き、今日のことを話せます。")
    case "ar": return ("احكِ", "LifeOS احكِ", "يفتح LifeOS مع الميكروفون لتحكي عن يومك.")
    case "it": return ("Racconta", "LifeOS Racconta", "Apre LifeOS con il microfono per raccontare la tua giornata.")
    case "ko": return ("말하기", "LifeOS 말하기", "마이크를 켠 채 LifeOS를 열어 하루를 말해요.")
    case "id": return ("Cerita", "LifeOS Cerita", "Buka LifeOS dengan mikrofon untuk menceritakan harimu.")
    case "pl": return ("Opowiedz", "LifeOS Opowiedz", "Otwiera LifeOS z mikrofonem, by opowiedzieć o swoim dniu.")
    case "hi": return ("बताएँ", "LifeOS बताएँ", "अपना दिन बताने के लिए LifeOS को माइक्रोफ़ोन के साथ खोलें।")
    case "zh-Hans": return ("讲述", "LifeOS 讲述", "打开 LifeOS 并启用麦克风，讲讲你的一天。")
    default: return ("Tell", "LifeOS Tell", "Opens LifeOS with the microphone to tell your day.")
    }
}

struct LifeOSTellEntry: TimelineEntry {
    let date: Date
}

struct LifeOSTellProvider: TimelineProvider {
    func placeholder(in context: Context) -> LifeOSTellEntry { LifeOSTellEntry(date: Date()) }

    func getSnapshot(in context: Context, completion: @escaping (LifeOSTellEntry) -> Void) {
        completion(LifeOSTellEntry(date: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LifeOSTellEntry>) -> Void) {
        completion(Timeline(entries: [LifeOSTellEntry(date: Date())], policy: .never))
    }
}

struct LifeOSTellWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    var entry: LifeOSTellEntry

    var body: some View {
        Group {
            if family == .accessoryCircular {
                ZStack {
                    AccessoryWidgetBackground()
                    Image(systemName: "mic.fill").font(.title3)
                }
                .accessibilityLabel(Text(verbatim: tellWidgetCopy().name))
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    Text("LifeOS")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    Spacer(minLength: 0)
                    Image(systemName: "mic.fill")
                        .font(.title)
                        .foregroundColor(Color(red: 0.78, green: 0.42, blue: 0.24))
                    Text(verbatim: tellWidgetCopy().label)
                        .font(.headline)
                        .foregroundColor(.white)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
        }
        .widgetURL(tellCaptureUrl)
        .containerBackground(for: .widget) {
            Color(red: 0.12, green: 0.12, blue: 0.10)
        }
    }
}

struct LifeOSTellWidget: Widget {
    let kind: String = "LifeOSTellWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LifeOSTellProvider()) { entry in
            LifeOSTellWidgetEntryView(entry: entry)
        }
        .configurationDisplayName(Text(verbatim: tellWidgetCopy().name))
        .description(Text(verbatim: tellWidgetCopy().description))
        .supportedFamilies([.systemSmall, .accessoryCircular])
    }
}
