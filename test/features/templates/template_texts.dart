import 'package:flutter/widgets.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';

/// The languages a template text is checked in; 'tr' is the authored text.
const templateLocales = <String, Locale>{
  'tr': Locale('tr'),
  'en': Locale('en'),
  'es_419': Locale('es', '419'),
  'pt_BR': Locale('pt', 'BR'),
  'de': Locale('de'),
  'fr': Locale('fr'),
  'ja': Locale('ja'),
  'ar': Locale('ar'),
  'it': Locale('it'),
  'ko': Locale('ko'),
  'id': Locale('id'),
  'pl': Locale('pl'),
  'hi': Locale('hi'),
  'zh_Hans': Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
};

/// Every localizable field of a template with its authored Turkish text.
Map<String, String> templateFields(PresetTemplate t) => {
  'title': t.title,
  'subtitle': t.subtitle,
  'description': t.description,
  'rationale': t.rationale,
  if (t.duration != null) 'duration': t.duration!,
  for (var i = 0; i < t.items.length; i++) ...{
    'item.$i.name': t.items[i].name,
    if (t.items[i].detail != null) 'item.$i.detail': t.items[i].detail!,
    if (t.items[i].note != null) 'item.$i.note': t.items[i].note!,
  },
  if (t.evidence != null) ...{
    for (var i = 0; i < t.evidence!.citations.length; i++)
      if (t.evidence!.citations[i].finding != null)
        'citation.$i.finding': t.evidence!.citations[i].finding!,
    if (t.evidence!.caveat != null) 'evidence.caveat': t.evidence!.caveat!,
    if (t.evidence!.safety != null) 'evidence.safety': t.evidence!.safety!,
  },
};
