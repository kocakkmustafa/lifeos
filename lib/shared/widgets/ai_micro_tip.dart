import 'package:flutter/material.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Canonical domain colour for a module key. Formerly `GlassTheme.moduleColor`.
Color _moduleColor(String module) {
  switch (module.toLowerCase()) {
    case 'health':
      return LifeTokens.domainHealth;
    case 'finance':
      return LifeTokens.domainFinance;
    case 'education':
      return LifeTokens.domainEducation;
    case 'life':
      return LifeTokens.domainLife;
    case 'vehicle':
      return LifeTokens.domainVehicle;
    default:
      return LifeTokens.accent;
  }
}

/// Small contextual AI tip card for embedding inside module screens.
/// Shows an AI avatar, a short message, and a dismiss button.
/// Fades out smoothly on dismiss.
class AiMicroTip extends StatefulWidget {
  final String message;
  final String module; // 'health', 'finance', 'education', 'life'

  const AiMicroTip({
    super.key,
    required this.message,
    this.module = 'health',
  });

  @override
  State<AiMicroTip> createState() => _AiMicroTipState();
}

class _AiMicroTipState extends State<AiMicroTip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;
  bool _dismissed = false;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.value = 1.0; // start visible
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  void _dismiss() async {
    await _fadeController.reverse();
    if (mounted) setState(() => _dismissed = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_dismissed) return const SizedBox.shrink();

    final accentColor = _moduleColor(widget.module);

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // AI avatar
            Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: LifeTokens.primaryGradient),
              ),
              child: const Icon(
                Icons.auto_awesome,
                size: 14,
                color: LifeTokens.onAccent,
              ),
            ),
            const SizedBox(width: 10),
            // Message
            Expanded(
              child: Text(
                widget.message,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: LifeTokens.inkSecondary,
                  height: 1.5,
                ).copyWith(
                  color: LifeTokens.inkPrimary,
                  fontSize: 13,
                  height: 1.45,
                ),
              ),
            ),
            const SizedBox(width: 6),
            // Dismiss
            GestureDetector(
              onTap: _dismiss,
              child: Icon(
                Icons.close_rounded,
                size: 16,
                color: LifeTokens.inkTertiary.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
