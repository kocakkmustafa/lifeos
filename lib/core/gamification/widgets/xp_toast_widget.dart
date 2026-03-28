import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/gamification/gamification_provider.dart';

/// A floating overlay that shows "+X XP" when experience points are earned.
///
/// Place this widget at the top of the widget tree (e.g. in a [Stack] inside
/// your main scaffold) so it can display above other content.
class XpToastWidget extends ConsumerStatefulWidget {
  const XpToastWidget({super.key});

  @override
  ConsumerState<XpToastWidget> createState() => _XpToastWidgetState();
}

class _XpToastWidgetState extends ConsumerState<XpToastWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  Timer? _dismissTimer;
  String _displayText = '';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _showToast(String text) {
    _dismissTimer?.cancel();
    setState(() => _displayText = text);
    _controller.forward(from: 0);

    _dismissTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        _controller.reverse().then((_) {
          if (mounted) {
            ref.read(gamificationProvider.notifier).clearLastXpEvent();
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(gamificationProvider, (previous, next) {
      final event = next.lastXpEvent;
      if (event != null &&
          (previous?.lastXpEvent == null ||
              previous!.lastXpEvent!.timestamp != event.timestamp)) {
        _showToast('+${event.xpAmount} XP');
      }
    });

    return Positioned(
      top: MediaQuery.of(context).padding.top + 16,
      left: 0,
      right: 0,
      child: Center(
        child: SlideTransition(
          position: _slideAnimation,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star_rounded,
                      color: Theme.of(context).colorScheme.onPrimary,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _displayText,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
