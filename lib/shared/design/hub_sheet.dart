// Shared "+" hub bottom sheet — the single scrollable menu every domain
// home screen (health / education / finance / vehicle) opens from its "+"
// CTA to surface quick-add, templates, and management links behind one
// button. Pure container + row extraction (design debt D6): callers own
// their own section labels, spacing, and row content — this file only owns
// the sheet chrome (shape, padding, drag handle, header) and the row
// tap/visual mechanics, ported byte-for-byte from the pre-extraction
// per-screen `_openHubSheet` / `_sheetRow` copies.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';

// ── showHubSheet ───────────────────────────────────────────────────
//
// Opens the shared hub bottom sheet: drag handle, [title]/[subtitle]
// header, then [children] as the scrollable body (section labels, spacers,
// and [HubSheetRow] rows — the caller composes these; this helper only
// owns the surrounding sheet chrome).

Future<void> showHubSheet(
  BuildContext context, {
  required String title,
  required String subtitle,
  required List<Widget> children,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return LifeGlass(
        padding: EdgeInsets.zero,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: LifePalette.of(context).line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(title, style: LifeType.h2(ctx).copyWith(fontSize: 18)),
                const SizedBox(height: 4),
                Text(subtitle, style: LifeType.caption(ctx)),
                const SizedBox(height: LifeTokens.space4),
                ...children,
              ],
            ),
          ),
        ),
      );
    },
  );
}

// ── HubSheetRow ────────────────────────────────────────────────────
//
// A single tappable row inside a [showHubSheet] menu: icon, title,
// subtitle, and a trailing chevron. Tapping dismisses the sheet, then
// navigates to [route]. Set [isLast] on the final row of a section to drop
// its bottom divider.

class HubSheetRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
  final bool isLast;

  const HubSheetRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pop();
        context.push(route);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isLast ? Colors.transparent : LifePalette.of(context).line,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: LifePalette.of(context).accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: LifeType.body(
                      context,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: LifeType.caption(context)),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: LifePalette.of(context).inkTertiary,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
