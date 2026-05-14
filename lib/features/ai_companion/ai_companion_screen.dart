import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/ai_companion/domain/providers/chat_provider.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// AI Companion sohbet ekranı — kişisel yaşam asistanıyla minimal chat UI.
class AiCompanionScreen extends ConsumerStatefulWidget {
  const AiCompanionScreen({super.key});

  @override
  ConsumerState<AiCompanionScreen> createState() => _AiCompanionScreenState();
}

class _AiCompanionScreenState extends ConsumerState<AiCompanionScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  static const _quickActions = [
    'Günlük özet',
    'Sağlık analizi',
    'Bütçe durumu',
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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: 'AI · Asistan',
        trailing: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: LifeTokens.success,
                ),
              ),
              const SizedBox(width: 6),
              Text('Çevrimiçi',
                  style: LifeType.caption(context).copyWith(fontSize: 12)),
            ],
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              itemCount: messages.length + (messages.length == 1 ? 1 : 0),
              itemBuilder: (context, index) {
                if (messages.length == 1 && index == 1) {
                  return _buildQuickActions();
                }
                return _buildBubble(messages[index]);
              },
            ),
          ),
          if (isLoading)
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: _buildTypingIndicator(),
              ),
            ),
          _buildInputBar(isLoading),
        ],
      ),
    );
  }

  Widget _buildBubble(dynamic msg) {
    final isUser = msg.role.name == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isUser
              ? LifeTokens.bgInset
              : LifeTokens.accent.withValues(alpha: 0.10),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: Radius.circular(isUser ? 14 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 14),
          ),
          border: Border.all(
            color: isUser
                ? LifeTokens.line
                : LifeTokens.accent.withValues(alpha: 0.25),
          ),
        ),
        child: Text(
          msg.content,
          style: LifeType.body(context).copyWith(
            color: LifeTokens.inkPrimary,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: LifeTokens.accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: LifeTokens.accent.withValues(alpha: 0.25)),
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
            label: Text(label,
                style: LifeType.body(context).copyWith(
                  fontSize: 13,
                  color: LifeTokens.accent,
                )),
            backgroundColor: LifeTokens.bgInset,
            side: const BorderSide(color: LifeTokens.accent),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(LifeTokens.radiusPill)),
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
      decoration: const BoxDecoration(
        color: LifeTokens.bgPrimary,
        border: Border(top: BorderSide(color: LifeTokens.line)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.mic_none_rounded,
                color: LifeTokens.inkTertiary),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Sesli giriş yakında aktif olacak')),
              );
            },
          ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: LifeTokens.bgInset,
                borderRadius:
                    BorderRadius.circular(LifeTokens.radiusPill),
                border: Border.all(color: LifeTokens.line),
              ),
              child: TextField(
                controller: _controller,
                enabled: !isLoading,
                style: LifeType.body(context).copyWith(
                    color: LifeTokens.inkPrimary, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Mesajınızı yazın...',
                  hintStyle: LifeType.body(context).copyWith(
                      color: LifeTokens.inkTertiary, fontSize: 14),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                ),
                textInputAction: TextInputAction.send,
                onSubmitted: isLoading ? null : (_) => _send(),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: LifeTokens.accent,
            ),
            child: IconButton(
              icon: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation(LifeTokens.bgPrimary),
                      ),
                    )
                  : const Icon(Icons.send_rounded,
                      color: LifeTokens.bgPrimary, size: 20),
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
          color: LifeTokens.accent.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}
