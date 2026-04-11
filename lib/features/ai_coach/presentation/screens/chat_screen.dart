import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_icon_button.dart';
import '../../../../core/widgets/atoms/app_text_field.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';
import '../providers/chat_providers.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});
  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() { _controller.dispose(); _scrollController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(chatMessagesProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'AI Koc'),
      body: Column(children: [
        Expanded(child: messagesAsync.when(
          data: (messages) => messages.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.smart_toy, size: 64, color: AppColors.primary.withValues(alpha: 0.5)),
                  const SizedBox(height: AppSpacing.md),
                  Text('Merhaba! Sana nasil yardimci olabilirim?', style: AppTypography.bodyLarge.copyWith(color: AppColors.textSecondary)),
                ]))
              : ListView.builder(
                  controller: _scrollController,
                  padding: AppSpacing.screenPadding,
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (_, i) {
                    final m = messages[i];
                    final isUser = m.role == 'user';
                    return Align(
                      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.75),
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: isUser ? AppColors.primary : AppColors.surface,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(12), topRight: const Radius.circular(12),
                            bottomLeft: Radius.circular(isUser ? 12 : 2), bottomRight: Radius.circular(isUser ? 2 : 12),
                          ),
                          border: isUser ? null : Border.all(color: AppColors.border),
                        ),
                        child: Text(m.content, style: AppTypography.bodyMedium),
                      ),
                    );
                  },
                ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const Center(child: Text('Hata')),
        )),
        // Input
        Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: const BoxDecoration(color: AppColors.surface, border: Border(top: BorderSide(color: AppColors.border))),
          child: SafeArea(child: Row(children: [
            Expanded(child: AppTextField(controller: _controller, hint: 'Mesajini yaz...', maxLines: 1)),
            const SizedBox(width: AppSpacing.xs),
            AppIconButton(icon: Icons.send, onPressed: () {}, color: AppColors.primary, backgroundColor: AppColors.primarySurface),
          ])),
        ),
      ]),
    );
  }
}
