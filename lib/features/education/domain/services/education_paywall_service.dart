import 'package:flutter/material.dart';
import 'package:lifeos/features/paywall/paywall_sheet.dart';
import 'package:lifeos/features/education/domain/entities/education_settings.dart';

/// Feature gating for Education: Free / Pro / Elite.
/// Use settings.paywallTier or override for dev.
class EducationPaywallService {
  EducationPaywallService(this._getSettings);

  final Future<EducationSettings> Function() _getSettings;

  Future<bool> get isPro async {
    final s = await _getSettings();
    return s.isPro;
  }

  Future<bool> get isElite async {
    final s = await _getSettings();
    return s.isElite;
  }

  Future<void> routeToPaywall(BuildContext context, {String? source}) async {
    await showPaywallSheet(context,
        domain: 'Education${source != null ? ' — $source' : ''}');
  }

  /// Show locked feature preview and "Unlock Pro" CTA.
  static Widget proBadge({VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFB88A3E).withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFB88A3E).withValues(alpha: 0.5)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock, size: 14, color: Color(0xFFB88A3E)),
            SizedBox(width: 4),
            Text('Pro',
                style: TextStyle(
                    color: Color(0xFFB88A3E),
                    fontSize: 11,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
