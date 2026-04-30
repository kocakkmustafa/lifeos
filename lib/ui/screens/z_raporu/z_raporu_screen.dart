import 'package:flutter/material.dart';

import 'package:lifeos/core/services/gemini_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

/// `/z-raporu` — gün-sonu debrief. Voice mode pending (STT pipeline TODO);
/// written mode is wired to Gemini with a graceful mock fallback.
class ZRaporuScreen extends StatefulWidget {
  const ZRaporuScreen({super.key});

  @override
  State<ZRaporuScreen> createState() => _ZRaporuScreenState();
}

class _ZRaporuScreenState extends State<ZRaporuScreen> {
  bool _writtenMode = false;
  final TextEditingController _ctl = TextEditingController();
  bool _processing = false;
  String? _result;

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  Future<void> _process() async {
    final text = _ctl.text.trim();
    if (text.isEmpty || _processing) return;
    setState(() => _processing = true);
    String summary;
    try {
      summary = await GeminiService.analyzeAndProcess(
        'Aşağıda kullanıcının gün-sonu özeti var. '
        'Verileri sağlık, finans, eğitim, yaşam, araç başlıklarına ayrıştır '
        've Türkçe kısa bir geri bildirim cümlesi ile bitir.\n\n$text',
      );
    } catch (_) {
      summary =
          'Anladım. Bugünü kaydettim. (Gemini bağlı değil — özet otomatik üretilemedi, ham metin Hive\'a yazıldı.)';
    }

    // Persist raw debrief regardless of AI success
    final raw = HiveService.readBox('z_raporu_entries');
    final existing = raw is List
        ? raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
        : <Map<String, dynamic>>[];
    existing.add({
      'id': 'z_${DateTime.now().millisecondsSinceEpoch}',
      'rawText': text,
      'aiSummary': summary,
      'createdAt': DateTime.now().toIso8601String(),
    });
    HiveService.writeBox('z_raporu_entries', existing);

    if (!mounted) return;
    setState(() {
      _processing = false;
      _result = summary;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Z-Raporu'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpace.s5),
              child: _writtenMode
                  ? _writtenView(context, t)
                  : _voiceView(context, t),
            ),
          ),
        ],
      ),
    );
  }

  Widget _voiceView(BuildContext context, LifeOsTheme t) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: AppSpace.s7),
        Text(
          'Bugünü 5 dakika anlat.',
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .titleLarge!
              .copyWith(fontSize: 24),
        ),
        const SizedBox(height: AppSpace.s3),
        Text(
          'Verileri ben kendim çıkarayım — sağlık, harcama, çalışma, mood — hepsi tek seferde.',
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 14, color: t.inkSecondary, height: 1.5),
        ),
        const SizedBox(height: AppSpace.s7),
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: t.bgElevated,
            shape: BoxShape.circle,
            border: Border.all(color: t.accent, width: 2),
          ),
          child: IconButton(
            icon: Icon(Icons.mic, size: 48, color: t.accent),
            onPressed: () {
              // STT pipeline lands in v1.1 — for now we redirect to written mode.
              setState(() => _writtenMode = true);
            },
            tooltip: 'Sesli kayıt v1.1\'de — şimdilik yazılı moda geç',
          ),
        ),
        const SizedBox(height: AppSpace.s5),
        Wrap(
          spacing: AppSpace.s2,
          children: const [
            AppChip(label: '5 dk'),
            AppChip(label: '3 dk'),
            AppChip(label: '1 dk'),
          ],
        ),
        const SizedBox(height: AppSpace.s5),
        TextButton(
          onPressed: () => setState(() => _writtenMode = true),
          child: const Text('Yazılı yapmayı tercih ediyorum'),
        ),
      ],
    );
  }

  Widget _writtenView(BuildContext context, LifeOsTheme t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Yazılı Z-Raporu',
            style: Theme.of(context).textTheme.titleLarge),
        Text('Bugünü serbestçe anlat. AI verileri ayrıştırıp özetler.',
            style: TextStyle(fontSize: 13, color: t.inkSecondary)),
        const SizedBox(height: AppSpace.s4),
        TextField(
          controller: _ctl,
          maxLines: 10,
          decoration: InputDecoration(
            hintText:
                'Bugün sabah 7\'de uyandım, kahvaltıda yumurta yedim, ofiste 3 saat odaklı çalıştım, akşam 5 km koştum, hafif yorgunum…',
            border: OutlineInputBorder(borderRadius: AppRadius.brMd),
          ),
        ),
        const SizedBox(height: AppSpace.s4),
        Row(
          children: [
            TextButton(
              onPressed: () => setState(() => _writtenMode = false),
              child: const Text('← Sesli moda dön'),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: _processing ? null : _process,
              icon: _processing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.auto_awesome_outlined),
              label: Text(_processing ? 'Analiz…' : 'Analiz et'),
            ),
          ],
        ),
        if (_result != null) ...[
          const SizedBox(height: AppSpace.s5),
          AiLineCard(role: 'Z-Raporu özeti', message: _result!),
        ],
      ],
    );
  }
}
