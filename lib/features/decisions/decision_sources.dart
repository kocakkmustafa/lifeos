import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// L2-224 — one proved figure with its sources one by one: the date and the
/// number each record gave, never the words of a record.
class DecisionSources extends StatelessWidget {
  const DecisionSources({
    super.key,
    required this.title,
    required this.sources,
  });

  final String title;
  final List<(SearchHit, String?)> sources;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final locale = l.localeName;
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text(title, style: LifeType.body(context)),
        subtitle: Text(
          l.periodAiSources(sources.length),
          style: LifeType.caption(context),
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (hit, value) in sources)
            Text(
              [
                DateFormat.MMMd(locale).format(
                  DateTime(
                    hit.day ~/ 10000,
                    hit.day ~/ 100 % 100,
                    hit.day % 100,
                  ),
                ),
                ?value,
              ].join(' · '),
              style: LifeType.caption(context),
            ),
        ],
      ),
    );
  }
}
