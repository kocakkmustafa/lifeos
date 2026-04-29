import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

// ─── /settings/profile ───────────────────────────────────────────────────────
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Kişisel bilgi', breadcrumb: 'Ben'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
              children: [
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('İsim'),
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Mustafa Kaan',
                  ),
                ),
                const SectionHeader('E-posta'),
                TextField(
                  decoration: InputDecoration(
                    hintText: 'kocakmkaan@gmail.com',
                  ),
                ),
                const SectionHeader('Doğum tarihi'),
                const MetricRow(label: 'Tarih', value: '15 Mayıs 1995'),
                const SectionHeader('Boy / Kilo'),
                const MetricRow(label: 'Boy', value: '178 cm'),
                const MetricRow(label: 'Kilo', value: '78.4 kg'),
                const SizedBox(height: AppSpace.s5),
                FilledButton(onPressed: () {}, child: const Text('Kaydet')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── /settings/backup ────────────────────────────────────────────────────────
class BackupScreen extends StatelessWidget {
  const BackupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Yedekleme & Senkron', breadcrumb: 'Ben · Veri'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                const AiLineCard(
                  message:
                      '"Verilerin AES-256 ile cihazda. Cloud sync opsiyonel — açtığında yalnızca senin Supabase hesabına gider."',
                ),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Cloud sync'),
                const MetricRow(label: 'Durum', value: 'Kapalı'),
                const MetricRow(label: 'Son senkron', value: '—'),
                const SizedBox(height: AppSpace.s3),
                FilledButton.icon(
                  icon: const Icon(Icons.cloud_upload_outlined),
                  label: const Text('Cloud Sync\'i aç'),
                  onPressed: () {},
                ),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Lokal yedek'),
                const MetricRow(label: 'Son yedek', value: 'Bugün 09:42'),
                const MetricRow(label: 'Boyut', value: '2.4 MB'),
                const SizedBox(height: AppSpace.s3),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                          onPressed: () {},
                          child: const Text('Yedekle')),
                    ),
                    const SizedBox(width: AppSpace.s3),
                    Expanded(
                      child: OutlinedButton(
                          onPressed: () {},
                          child: const Text('Geri yükle')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── /settings/export ────────────────────────────────────────────────────────
class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  String _format = 'csv';
  String _range = '30d';

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Dışa aktar', breadcrumb: 'Ben · Veri'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                const SectionHeader('Format'),
                Wrap(
                  spacing: AppSpace.s2,
                  children: [
                    AppChip(
                        label: 'CSV',
                        active: _format == 'csv',
                        onTap: () => setState(() => _format = 'csv')),
                    AppChip(
                        label: 'JSON',
                        active: _format == 'json',
                        onTap: () => setState(() => _format = 'json')),
                    AppChip(
                        label: 'PDF',
                        active: _format == 'pdf',
                        onTap: () => setState(() => _format = 'pdf')),
                  ],
                ),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Tarih aralığı'),
                Wrap(
                  spacing: AppSpace.s2,
                  children: [
                    AppChip(
                        label: 'Son 7 gün',
                        active: _range == '7d',
                        onTap: () => setState(() => _range = '7d')),
                    AppChip(
                        label: 'Son 30 gün',
                        active: _range == '30d',
                        onTap: () => setState(() => _range = '30d')),
                    AppChip(
                        label: 'Tümü',
                        active: _range == 'all',
                        onTap: () => setState(() => _range = 'all')),
                  ],
                ),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Alanlar'),
                ...['Sağlık', 'Finans', 'Eğitim', 'Yaşam', 'Araç', 'Tracker\'lar']
                    .map((d) => CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: true,
                          title: Text(d, style: TextStyle(fontSize: 14)),
                          onChanged: (_) {},
                        )),
                const SizedBox(height: AppSpace.s5),
                FilledButton.icon(
                  icon: const Icon(Icons.file_download_outlined),
                  label: const Text('Dışa aktar'),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── /settings/privacy ───────────────────────────────────────────────────────
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  Future<void> _open(String url) async {
    await launchUrl(Uri.parse(url));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Gizlilik', breadcrumb: 'Ben · Hesap'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                const AiLineCard(
                  message:
                      '"Verilerin cihazda AES-256 ile şifreli. Cloud Sync ve Gemini AI opsiyonel — istediğin zaman kapatırsın."',
                ),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Şifreleme'),
                const MetricRow(label: 'Lokal DB', value: 'AES-256 (SQLCipher)'),
                const MetricRow(label: 'Önbellek', value: 'AES-256 (Hive)'),
                const MetricRow(label: 'İletim', value: 'TLS 1.3 (HTTPS-only)'),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Belgeler'),
                _LinkRow(
                    label: 'Gizlilik politikası',
                    url:
                        'https://kocakkmustafa.github.io/lifeos-policies/privacy.html',
                    onOpen: _open),
                _LinkRow(
                    label: 'Hizmet şartları',
                    url:
                        'https://kocakkmustafa.github.io/lifeos-policies/terms.html',
                    onOpen: _open),
                _LinkRow(
                    label: 'Destek',
                    url:
                        'https://kocakkmustafa.github.io/lifeos-policies/support.html',
                    onOpen: _open),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('KVKK'),
                FilledButton.icon(
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Tüm verilerimi sil'),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  final String label;
  final String url;
  final Future<void> Function(String) onOpen;
  const _LinkRow(
      {required this.label, required this.url, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return InkWell(
      onTap: () => onOpen(url),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.line)),
        ),
        child: Row(
          children: [
            Expanded(
                child: Text(label,
                    style: TextStyle(fontSize: 14, color: t.inkPrimary))),
            Icon(Icons.open_in_new, size: 16, color: t.inkTertiary),
          ],
        ),
      ),
    );
  }
}

// ─── /settings/notifications ─────────────────────────────────────────────────
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Bildirimler', breadcrumb: 'Ben · Bağlantılar'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: const [
                _NotifToggle(
                    label: 'Sabah brifingi',
                    description: '07:00 — günün özeti',
                    initial: true),
                _NotifToggle(
                    label: 'İlaç hatırlatma',
                    description: 'Sabah / öğlen / akşam',
                    initial: true),
                _NotifToggle(
                    label: 'Bütçe uyarısı',
                    description: '%80 aşıma yaklaştığında',
                    initial: true),
                _NotifToggle(
                    label: 'Z-Raporu hatırlatma',
                    description: '22:00 — gün-sonu',
                    initial: true),
                _NotifToggle(
                    label: 'Servis hatırlatma',
                    description: 'Bakım 30 gün öncesinden',
                    initial: false),
                _NotifToggle(
                    label: 'Streak uyarısı',
                    description: 'Kırılma riskinde',
                    initial: false),
                _NotifToggle(
                    label: 'Cross-domain bulgu',
                    description: 'AI yeni örüntü tespit ettiğinde',
                    initial: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotifToggle extends StatefulWidget {
  final String label;
  final String description;
  final bool initial;
  const _NotifToggle(
      {required this.label,
      required this.description,
      required this.initial});

  @override
  State<_NotifToggle> createState() => _NotifToggleState();
}

class _NotifToggleState extends State<_NotifToggle> {
  late bool _on = widget.initial;

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: t.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.label,
                    style:
                        TextStyle(fontSize: 14, color: t.inkPrimary)),
                Text(widget.description,
                    style:
                        TextStyle(fontSize: 12, color: t.inkTertiary)),
              ],
            ),
          ),
          Switch(value: _on, onChanged: (v) => setState(() => _on = v)),
        ],
      ),
    );
  }
}

// ─── /settings/diagnostics ───────────────────────────────────────────────────
class DiagnosticsScreen extends StatelessWidget {
  const DiagnosticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Tanı & Log', breadcrumb: 'Ben · Hakkında'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: const [
                SectionHeader('Sürüm'),
                MetricRow(label: 'LifeOS', value: 'v1.0.0+3'),
                MetricRow(label: 'Flutter', value: '3.24.x'),
                MetricRow(label: 'Dart', value: '3.5.x'),
                SectionHeader('Performans'),
                MetricRow(label: 'Cold start', value: '— ms'),
                MetricRow(label: 'Hive boyutu', value: '2.4 MB'),
                MetricRow(label: 'Drift boyutu', value: '8.1 MB'),
                SectionHeader('Hata kayıtları'),
                MetricRow(label: 'Son 7 gün', value: '0', sub: 'log temiz'),
                SectionHeader('Sentry'),
                MetricRow(
                    label: 'Durum',
                    value: 'Devre dışı',
                    sub: 'v1.1\'de aktive olur'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── /settings/health-connect ────────────────────────────────────────────────
class HealthConnectScreen extends StatelessWidget {
  const HealthConnectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(
              title: 'Sağlık Bağlantısı',
              breadcrumb: 'Ben · Bağlantılar'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: const [
                AiLineCard(
                  message:
                      '"İzinler tamamen senin kontrolünde. iOS Ayarlar veya Health Connect üzerinden istediğin zaman kapatırsın."',
                ),
                SizedBox(height: AppSpace.s5),
                SectionHeader('İzinler'),
                MetricRow(label: 'Adım', value: '✓', sub: 'okuma'),
                MetricRow(label: 'Kalp atışı', value: '✓', sub: 'okuma'),
                MetricRow(label: 'Uyku', value: '✓', sub: 'okuma'),
                MetricRow(label: 'Egzersiz', value: '✓', sub: 'okuma + yazma'),
                MetricRow(label: 'Kalori', value: '—', sub: 'pasif'),
                MetricRow(label: 'HRV', value: '✓', sub: 'okuma'),
                SizedBox(height: AppSpace.s4),
                SectionHeader('Son senkron'),
                MetricRow(label: 'Tarih', value: 'Bugün 14:30'),
                MetricRow(label: 'Yeni kayıt', value: '142'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
