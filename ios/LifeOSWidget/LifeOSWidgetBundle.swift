//
//  LifeOSWidgetBundle.swift
//  LifeOSWidget
//
//  v2 L9.1 — HAZIRLIK dosyası. Bu dosya henüz hiçbir Xcode target'ına dahil
//  DEĞİL (pbxproj'a dokunulmadı) — bir sonraki Xcode ortak oturumunda
//  "LifeOSWidget" Widget Extension target'ı oluşturulup bu dosyalar o
//  target'a eklendiğinde derlemeye girecek. Adım adım talimat:
//  ventures/lifeos/workspace/IOS-WIDGET-ORTAK-OTURUM.md
//
//  WidgetBundle: birden çok widget aynı extension'da yaşayabilsin diye
//  Apple'ın önerdiği giriş noktası — `@main` doğrudan tek bir Widget'a değil,
//  bu bundle'a bağlanır (ileride ikinci bir widget eklenirse buraya eklenir).
//

import SwiftUI
import WidgetKit

@main
struct LifeOSWidgetBundle: WidgetBundle {
    var body: some Widget {
        LifeOSTodayWidget()
        LifeOSTellWidget()
    }
}
