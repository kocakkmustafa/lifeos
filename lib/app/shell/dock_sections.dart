/// Gümüş Erik dok bölümleri (LIFE-UI-01).
///
/// Dok dört bölümdür: `today` (Bugün) · `home` (Keşfet) · `insights` (İçgörü) ·
/// `me` (Ben). Her üst düzey ekran yolu bir bölüme eşlenir; eşlemede olmayan
/// yol (ayrıntı, form, oynatıcı, sohbet) dok GÖSTERMEZ — eski alt çubuk da
/// yalnız bu üst düzey ekranlarda vardı.
///
/// EŞLEME (eski sekme → dok bölümü; hiçbir ekran erişilemez hâle gelmez):
///  * Bugün   : /today · /today/lifecenter (Yaşam merkezi) · /search (Arama)
///  * Keşfet  : /home (alan merkezi) · /health (Sağlık) · /finance, /finance/
///              budget|goals|portfolio|subscriptions|forecast|quick-entry (Finans) · /education (Eğitim) ·
///              /life-dashboard (Yaşam) · /assets (Varlıklar)
///  * İçgörü  : /insights/cross-domain (alanlar arası) · /brain/insights
///              (Beyin) · /weekly · /monthly
///  * Ben     : /settings ve /settings/* alt ekranları (LIFE-UI-07) · /legal/* ·
///              /categories
/// Sağlık ve Yaşam ayrıntı yolları (/today/health/*, /health/*, /life/*) bu
/// eşlemede OLMADIĞI için dok göstermez (LIFE-UI-04); yalnız `/health`
/// (Keşfet) üst düzeydir.
/// Dok bölümlerinde girişi olmayan alt ekranlar (ör. /routines, /programs,
/// /trackers, /templates/library, /brain/z-report) mevcut
/// menülerinden açılmaya devam eder; yolları değişmedi.
const Map<String, String> kDockSectionByPath = {
  '/today': 'today',
  '/today/lifecenter': 'today',
  '/search': 'today',
  '/home': 'home',
  '/health': 'home',
  '/finance': 'home',
  '/finance/budget': 'home',
  '/finance/goals': 'home',
  '/finance/portfolio': 'home',
  '/finance/subscriptions': 'home',
  '/finance/forecast': 'home',
  '/finance/quick-entry': 'home',
  '/education': 'home',
  '/life-dashboard': 'home',
  '/assets': 'home',
  '/insights/cross-domain': 'insights',
  '/brain/insights': 'insights',
  '/weekly': 'insights',
  '/monthly': 'insights',
  '/settings': 'me',
  '/settings/profile': 'me',
  '/settings/today-focus': 'me',
  '/settings/mentor-persona': 'me',
  '/settings/ai-memory': 'me',
  '/settings/people': 'me',
  '/settings/mcp': 'me',
  '/settings/mcp/authorize': 'me',
  '/settings/finance-rules': 'me',
  '/settings/health-logs': 'me',
  '/settings/backup': 'me',
  '/settings/export': 'me',
  '/settings/export-all': 'me',
  '/settings/import': 'me',
  '/settings/archive-center': 'me',
  '/settings/privacy': 'me',
  '/settings/your-data': 'me',
  '/settings/diagnostics': 'me',
  '/legal/privacy': 'me',
  '/legal/terms': 'me',
  '/categories': 'me',
};

/// Dok bölümü kimliği; dok gösterilmeyecekse null.
String? dockSectionForPath(String path) {
  final clean = path.length > 1 && path.endsWith('/')
      ? path.substring(0, path.length - 1)
      : path;
  return kDockSectionByPath[clean];
}
