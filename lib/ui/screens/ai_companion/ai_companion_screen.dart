import 'package:flutter/material.dart';

import 'package:lifeos/core/services/gemini_service.dart';
import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

/// `/ai-companion` — multi-agent chat (Coach / Dietitian / Psych / Finance / Mentor).
/// Gemini-backed when `--dart-define=GEMINI_API_KEY=…` is provided; otherwise
/// gracefully falls back to a mock response so the screen always renders.
class AiCompanionScreen extends StatefulWidget {
  const AiCompanionScreen({super.key});

  @override
  State<AiCompanionScreen> createState() => _AiCompanionScreenState();
}

class _AiCompanionScreenState extends State<AiCompanionScreen> {
  final TextEditingController _ctl = TextEditingController();
  final List<_Msg> _messages = [
    _Msg(
      role: 'KOÇ',
      text:
          '"Bu hafta antrenmanların düzgün gidiyor. Ayağına dikkat ettiğini fark ettim — devam et."',
      fromAi: true,
    ),
  ];
  bool _waiting = false;

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _ctl.text.trim();
    if (text.isEmpty || _waiting) return;
    setState(() {
      _messages.add(_Msg(text: text, fromAi: false));
      _ctl.clear();
      _waiting = true;
    });

    String reply;
    try {
      reply = await GeminiService.analyzeAndProcess(text);
    } catch (_) {
      // Graceful fallback: no API key, no network, or API error.
      reply = _mockReply(text);
    }

    if (!mounted) return;
    setState(() {
      _messages.add(_Msg(role: 'KOÇ', text: reply, fromAi: true));
      _waiting = false;
    });
  }

  String _mockReply(String prompt) {
    final lower = prompt.toLowerCase();
    if (lower.contains('antrenman') || lower.contains('spor')) {
      return '"Sağlık verilerine göre bugün hafif bir kardiyo seansı en iyisi. 20 dk yürüyüş ya da 15 dk bisiklet yeterli."';
    }
    if (lower.contains('bütçe') || lower.contains('harcama') ||
        lower.contains('para')) {
      return '"Son 30 günde abonelik harcamaların ayda ₺480. 2 abonelik 60 günden uzun süredir kullanılmıyor — ₺240 tasarruf fırsatı."';
    }
    if (lower.contains('uyku')) {
      return '"Son hafta uyku verimin %85. Yatma saatini 23:00\'e çekersen toparlanma puanın ortalama 6 puan artar."';
    }
    return '"Anladım. Yarın sabaha bunu üzerinde düşünmüş olarak geleyim — şu an Gemini bağlantısı yok, bu yüzden derin analiz veremem."';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'AI Asistan'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                if (_messages.length <= 1) ...[
                  Text('Ne sorabilirsin?',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppSpace.s3),
                  Wrap(
                    spacing: AppSpace.s2,
                    runSpacing: AppSpace.s2,
                    children: const [
                      AppChip(label: 'Bu haftanın özeti'),
                      AppChip(label: 'Kilo trendimi yorumla'),
                      AppChip(label: 'Bütçemde ne tasarruf edebilirim?'),
                      AppChip(label: 'Bugün antrenman yapabilir miyim?'),
                    ],
                  ),
                  const SizedBox(height: AppSpace.s5),
                ],
                for (final m in _messages)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.s4),
                    child: m.fromAi
                        ? AiLineCard(role: m.role, message: m.text)
                        : Container(
                            margin:
                                const EdgeInsets.only(left: AppSpace.s7),
                            padding: const EdgeInsets.all(AppSpace.s3),
                            decoration: BoxDecoration(
                              color: t.bgInset,
                              borderRadius: AppRadius.brMd,
                            ),
                            child: Text(m.text,
                                style: TextStyle(
                                    fontSize: 14, color: t.inkPrimary)),
                          ),
                  ),
              ],
            ),
          ),
          // Composer
          Container(
            padding: const EdgeInsets.fromLTRB(
                AppSpace.s5, AppSpace.s2, AppSpace.s5, AppSpace.s4),
            decoration: BoxDecoration(
              color: t.bgPrimary,
              border: Border(top: BorderSide(color: t.line)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctl,
                      decoration: const InputDecoration(
                        hintText: 'Sor… (mesaj veya ses)',
                      ),
                      maxLines: 3,
                      minLines: 1,
                    ),
                  ),
                  const SizedBox(width: AppSpace.s2),
                  IconButton(
                      icon: const Icon(Icons.mic_outlined),
                      tooltip: 'Sesli mesaj',
                      onPressed: () {}),
                  IconButton(
                      icon: _waiting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2),
                            )
                          : const Icon(Icons.send_outlined),
                      tooltip: 'Gönder',
                      onPressed: _waiting ? null : _send),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Msg {
  final String text;
  final String? role;
  final bool fromAi;
  _Msg({required this.text, this.role, this.fromAi = false});
}
