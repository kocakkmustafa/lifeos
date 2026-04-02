import 'package:flutter/material.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// AI Companion chat screen -- a WhatsApp/Telegram-style minimal chat UI
/// where the user can interact with their personal life assistant.
class AiCompanionScreen extends StatefulWidget {
  const AiCompanionScreen({super.key});

  @override
  State<AiCompanionScreen> createState() => _AiCompanionScreenState();
}

class _AiCompanionScreenState extends State<AiCompanionScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];

  static const _welcomeMessage =
      'Merhaba! Ben senin kisisel yasam asistaninim. '
      'Saglik, finans, egitim veya yasam hedeflerin hakkinda konusabiliriz.';

  static const _quickActions = [
    'Gunluk ozet',
    'Saglik analizi',
    'Butce durumu',
    'Hedef takibi',
  ];

  @override
  void initState() {
    super.initState();
    // Seed with welcome message from the AI.
    _messages.add(_ChatMessage(text: _welcomeMessage, isUser: false));
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send([String? override]) {
    final text = (override ?? _controller.text).trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(_ChatMessage(text: text, isUser: true));
      _controller.clear();
    });

    // Simulate AI response after a short delay.
    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      setState(() {
        _messages.add(_ChatMessage(
          text: 'Bu ozellik yakinda aktif olacak. '
              'Su an sadece UI onizlemesi gosteriliyor.',
          isUser: false,
        ));
      });
      _scrollToBottom();
    });

    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ── Build ──────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: GlassTheme.backgroundGradient,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: GlassTheme.bgSecondary.withValues(alpha: 0.85),
          title: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: GlassTheme.primaryGradient,
                  ),
                ),
                child: const Icon(Icons.auto_awesome, size: 18, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('AI Asistan', style: GlassTheme.headingSmall.copyWith(fontSize: 16)),
                  Text('Cevrimici', style: GlassTheme.bodySmall.copyWith(color: GlassTheme.success, fontSize: 11)),
                ],
              ),
            ],
          ),
          elevation: 0,
        ),
        body: Column(
          children: [
            // ── Messages list ──
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                itemCount: _messages.length + (_messages.length == 1 ? 1 : 0),
                itemBuilder: (context, index) {
                  // Show quick-action chips right after the welcome message.
                  if (_messages.length == 1 && index == 1) {
                    return _buildQuickActions();
                  }
                  return _buildBubble(_messages[index]);
                },
              ),
            ),

            // ── Input bar ──
            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildBubble(_ChatMessage msg) {
    final isUser = msg.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isUser ? GlassTheme.bgElevated : GlassTheme.primary.withValues(alpha: 0.15),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
          border: Border.all(
            color: isUser ? GlassTheme.cardBorder : GlassTheme.primary.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
        child: Text(
          msg.text,
          style: GlassTheme.bodyMedium.copyWith(
            color: GlassTheme.textPrimary,
            height: 1.45,
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: _quickActions.map((label) {
          return ActionChip(
            label: Text(label, style: GlassTheme.bodySmall.copyWith(color: GlassTheme.primary)),
            backgroundColor: GlassTheme.primaryMuted,
            side: BorderSide(color: GlassTheme.primary.withValues(alpha: 0.3)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            onPressed: () => _send(label),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: EdgeInsets.only(
        left: 12,
        right: 8,
        top: 10,
        bottom: MediaQuery.of(context).padding.bottom + 10,
      ),
      decoration: BoxDecoration(
        color: GlassTheme.bgSecondary.withValues(alpha: 0.9),
        border: Border(top: BorderSide(color: GlassTheme.cardBorder, width: 1)),
      ),
      child: Row(
        children: [
          // Mic button (UI only)
          IconButton(
            icon: const Icon(Icons.mic_none_rounded, color: GlassTheme.textSecondary),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Sesli giris yakinda aktif olacak')),
              );
            },
          ),
          // Text field
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: GlassTheme.bgTertiary,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: GlassTheme.cardBorder),
              ),
              child: TextField(
                controller: _controller,
                style: GlassTheme.bodyMedium.copyWith(color: GlassTheme.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Mesajinizi yazin...',
                  hintStyle: GlassTheme.bodyMedium.copyWith(color: GlassTheme.textTertiary),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
              ),
            ),
          ),
          const SizedBox(width: 6),
          // Send button
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(colors: GlassTheme.primaryGradient),
            ),
            child: IconButton(
              icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
              onPressed: _send,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isUser;
  _ChatMessage({required this.text, required this.isUser});
}
