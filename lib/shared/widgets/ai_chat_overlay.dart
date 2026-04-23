import 'package:flutter/material.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// Chat overlay that slides up from the bottom.
/// Starts as a compact card; drag up to expand to half-screen.
class AiChatOverlay extends StatefulWidget {
  final VoidCallback onClose;

  const AiChatOverlay({super.key, required this.onClose});

  @override
  State<AiChatOverlay> createState() => _AiChatOverlayState();
}

class _AiChatOverlayState extends State<AiChatOverlay>
    with SingleTickerProviderStateMixin {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final List<_ChatMsg> _messages = [];

  late final AnimationController _slideController;
  late final Animation<Offset> _slideAnimation;

  // Height fraction: 0.45 = compact, 0.75 = expanded
  double _heightFraction = 0.50;
  bool _expanded = false;

  static const _defaultMessages = [
    'Gunaydin! Bugun 3 gorevin var. Once sabah rutinini tamamlayalim mi?',
    'Dun gece uyku suren normalin altindaydi. Bugun erken yatmayi dusunebilirsin.',
  ];

  static const _quickChips = [
    'Gunluk Ozet',
    'Onerim var',
    'Nasil hissediyorsun?',
  ];

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    _slideController.forward();

    for (final msg in _defaultMessages) {
      _messages.add(_ChatMsg(text: msg, isUser: false));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _send([String? override]) {
    final text = (override ?? _controller.text).trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(_ChatMsg(text: text, isUser: true));
      _controller.clear();
    });

    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() {
        _messages.add(_ChatMsg(
          text: 'Bu ozellik yakinda aktif olacak. Simdilik UI onizlemesi.',
          isUser: false,
        ));
      });
      _scrollToEnd();
    });

    _scrollToEnd();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _toggleExpand() {
    setState(() {
      _expanded = !_expanded;
      _heightFraction = _expanded ? 0.78 : 0.50;
    });
  }

  void _close() async {
    await _slideController.reverse();
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final overlayHeight = screenHeight * _heightFraction;

    return Positioned(
      left: 12,
      right: 12,
      bottom: 88, // above bottom nav
      child: SlideTransition(
        position: _slideAnimation,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          height: overlayHeight,
          decoration: BoxDecoration(
            color: GlassTheme.bgSecondary.withValues(alpha: 0.97),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: GlassTheme.cardBorder, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 24,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Column(
              children: [
                _buildHeader(),
                Expanded(child: _buildMessageList()),
                if (_messages.length <= _defaultMessages.length)
                  _buildQuickChips(),
                _buildInput(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return GestureDetector(
      onTap: _toggleExpand,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: GlassTheme.cardBorder, width: 1),
          ),
        ),
        child: Row(
          children: [
            // AI avatar
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: GlassTheme.primaryGradient),
              ),
              child: const Icon(Icons.auto_awesome, size: 16, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI Asistan',
                    style: GlassTheme.headingSmall.copyWith(fontSize: 15),
                  ),
                  Text(
                    'Cevrimici',
                    style: GlassTheme.bodySmall.copyWith(
                      color: GlassTheme.success,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            // Expand / collapse
            IconButton(
              icon: Icon(
                _expanded ? Icons.expand_more_rounded : Icons.expand_less_rounded,
                color: GlassTheme.textSecondary,
                size: 22,
              ),
              tooltip: _expanded ? 'Daralt' : 'Genişlet',
              onPressed: _toggleExpand,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              padding: EdgeInsets.zero,
            ),
            // Close
            IconButton(
              icon: const Icon(Icons.close_rounded, color: GlassTheme.textSecondary, size: 20),
              tooltip: 'Kapat',
              onPressed: _close,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              padding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      itemCount: _messages.length,
      itemBuilder: (context, index) => _buildBubble(_messages[index]),
    );
  }

  Widget _buildBubble(_ChatMsg msg) {
    final isUser = msg.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isUser) ...[
              // Small AI avatar
              Container(
                width: 22,
                height: 22,
                margin: const EdgeInsets.only(right: 6, bottom: 2),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: GlassTheme.primaryGradient),
                ),
                child: const Icon(Icons.auto_awesome, size: 11, color: Colors.white),
              ),
            ],
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: isUser
                      ? GlassTheme.bgElevated
                      : GlassTheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(14),
                    topRight: const Radius.circular(14),
                    bottomLeft: Radius.circular(isUser ? 14 : 4),
                    bottomRight: Radius.circular(isUser ? 4 : 14),
                  ),
                  border: Border.all(
                    color: isUser
                        ? GlassTheme.cardBorder
                        : GlassTheme.primary.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: Text(
                  msg.text,
                  style: GlassTheme.bodyMedium.copyWith(
                    color: GlassTheme.textPrimary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        children: _quickChips.map((label) {
          return ActionChip(
            label: Text(
              label,
              style: GlassTheme.bodySmall.copyWith(
                color: GlassTheme.primary,
                fontSize: 12,
              ),
            ),
            backgroundColor: GlassTheme.primaryMuted,
            side: BorderSide(color: GlassTheme.primary.withValues(alpha: 0.25)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
            onPressed: () => _send(label),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 8, 10),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: GlassTheme.cardBorder, width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: GlassTheme.bgTertiary,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: GlassTheme.cardBorder),
              ),
              child: TextField(
                controller: _controller,
                style: GlassTheme.bodyMedium.copyWith(
                  color: GlassTheme.textPrimary,
                  fontSize: 13,
                ),
                decoration: InputDecoration(
                  hintText: 'Mesajini yaz...',
                  hintStyle: GlassTheme.bodyMedium.copyWith(
                    color: GlassTheme.textTertiary,
                    fontSize: 13,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  isDense: true,
                ),
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: GlassTheme.primaryGradient),
            ),
            child: IconButton(
              icon: const Icon(Icons.send_rounded, color: Colors.white, size: 16),
              tooltip: 'Gönder',
              onPressed: _send,
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatMsg {
  final String text;
  final bool isUser;
  _ChatMsg({required this.text, required this.isUser});
}
