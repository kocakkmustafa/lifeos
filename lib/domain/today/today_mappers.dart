import 'package:lifeos/domain/today/today_models.dart';

Module parseModule(String val) {
  switch (val.toLowerCase()) {
    case 'health':
      return Module.health;
    case 'finance':
      return Module.finance;
    case 'education':
      return Module.education;
    case 'life':
      return Module.life;
    default:
      return Module.life;
  }
}

TrackerType parseTrackerType(String val) {
  switch (val.toLowerCase()) {
    case 'number':
      return TrackerType.number;
    case 'boolean':
      return TrackerType.boolean;
    case 'duration':
      return TrackerType.duration;
    case 'scale':
      return TrackerType.scale;
    case 'checklist':
      return TrackerType.checklist;
    case 'text':
      return TrackerType.text;
    case 'money':
      return TrackerType.money;
    default:
      return TrackerType.number;
  }
}

Aggregation parseAggregation(String val) {
  switch (val.toLowerCase()) {
    case 'sum':
      return Aggregation.sum;
    case 'last':
      return Aggregation.last;
    case 'avg':
      return Aggregation.avg;
    case 'max':
      return Aggregation.max;
    case 'min':
      return Aggregation.min;
    default:
      return Aggregation.last;
  }
}
