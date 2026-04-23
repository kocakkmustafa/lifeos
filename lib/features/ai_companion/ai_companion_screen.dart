import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/ai_companion/domain/providers/chat_provider.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// AI Companion chat screen -- a WhatsApp/Telegram-style minimal chat UI
/// where the user can interact with their personal life assistant.
class AiCompanionScreen extends ConsumerStatefulWidget {
  const AiCompanionScreen({super.key});

  @override
  ConsumerState<AiCompanionScreen> createState() => _AiCompanionScreenState();
}

class _AiCompanionScreenState extends ConsumerState<AiCompanionScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  static const _quickActions = [
    'Gunluk ozet',
    'Saglik analizi',
    'Butce durumu',
    'Hedef takibi',
  ];

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send([String? override]) {
    final text = (override ?? _controller.text).trim();
    if (text.isEmpty) return;

    _controller.clear();
    ref.read(chatProvider.notifier).sendMessage(text);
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

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);
    final messages = chatState.messages;
    final isLoading = chatState.isLoading;

    // Auto-scroll when new messages arrive
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });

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
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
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
                itemCount: messages.length + (messages.length == 1 ? 1 : 0),
                itemBuilder: (context, index) {
                  // Show quick-action chips right after the welcome message.
                  if (messages.length == 1 && index == 1) {
                    return _buildQuickActions();
                  }
                  return _buildBubble(messages[index]);
                },
              ),
            ),

            // Show typing indicator while loading
            if (isLoading)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _buildTypingIndicator(),
                ),
              ),

            // ── Input bar ──
            _buildInputBar(isLoading),
          ],
        ),
      ),
    );
  }

  Widget _buildBubble(dynamic msg) {
    final isUser = msg.role.name == 'user';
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
          msg.content,
          style: GlassTheme.bodyMedium.copyWith(
            color: GlassTheme.textPrimary,
            height: 1.45,
          ),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: GlassTheme.primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: GlassTheme.primary.withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _AnimatedDot(delay: 0),
          SizedBox(width: 4),
          _AnimatedDot(delay: 1),
          SizedBox(width: 4),
          _AnimatedDot(delay: 2),
        ],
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

  Widget _buildInputBar(bool isLoading) {
    return Container(
      padding: EdgeInsets.only(
        left: 12,
        right: 8,
        top: 10,
        bottom: MediaQuery.of(context).padding.bottom + 10,
      ),
      decoration: BoxDecoration(
        color: GlassTheme.bgSecondary.withValues(alpha: 0.9),
        border: const Border(top: BorderSide(color: GlassTheme.cardBorder, width: 1)),
      ),
      child: Row(
        children: [
          // Mic button (UI only)
          IconButton(
            icon: const Icon(Icons.mic_none_rounded, color: GlassTheme.textSecondary),
            tooltip: 'Sesli giriş',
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
                enabled: !isLoading,
                style: GlassTheme.bodyMedium.copyWith(color: GlassTheme.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Mesajinizi yazin...',
                  hintStyle: GlassTheme.bodyMedium.copyWith(color: GlassTheme.textTertiary),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                textInputAction: TextInputAction.send,
                onSubmitted: isLoading ? null : (_) => _send(),
              ),
            ),
          ),
          const SizedBox(width: 6),
          // Send button
          Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: GlassTheme.primaryGradient),
            ),
            child: IconButton(
              icon: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : const Icon(Icons.send_rounded, color: Colors.white, size: 20),
              tooltip: 'Gönder',
              onPressed: isLoading ? null : _send,
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedDot extends StatefulWidget {
  final int delay;
  const _AnimatedDot({required this.delay});

  @override
  State<_AnimatedDot> createState() => _AnimatedDotState();
}

class _AnimatedDotState extends State<_AnimatedDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..repeat(reverse: true);
    Future.delayed(Duration(milliseconds: 150 * widget.delay), () {
      if (mounted) {
        _controller.forward(from: 0.3);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: Tween(begin: 0.6, end: 1.0).animate(_controller),
      child: Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: GlassTheme.primary.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}
