import 'sources.dart';

class DayEvent {
  final String id;
  final String dayId;
  final LifeosModule module;
  final LifeosEntity entity;
  final LifeosAction action;
  final Map<String, dynamic> payload;
  final ValueSource source;
  final DateTime clientTs;
  final DateTime? serverTs;
  final bool isDeleted;
  final int version;

  const DayEvent({
    required this.id,
    required this.dayId,
    required this.module,
    required this.entity,
    required this.action,
    required this.payload,
    required this.source,
    required this.clientTs,
    this.serverTs,
    this.isDeleted = false,
    this.version = 1,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dayId': dayId,
      'module': module.toJson(),
      'entity': entity.toJson(),
      'action': action.toJson(),
      'payload': payload,
      'source': source.toJson(),
      'clientTs': clientTs.toIso8601String(),
      'serverTs': serverTs?.toIso8601String(),
      'isDeleted': isDeleted,
      'version': version,
    };
  }

  factory DayEvent.fromJson(Map<String, dynamic> json) {
    return DayEvent(
      id: json['id'] as String,
      dayId: json['dayId'] as String,
      module: LifeosModule.fromJson(json['module'] as String),
      entity: LifeosEntity.fromJson(json['entity'] as String),
      action: LifeosAction.fromJson(json['action'] as String),
      payload: json['payload'] as Map<String, dynamic>,
      source: ValueSource.fromJson(json['source'] as String),
      clientTs: DateTime.parse(json['clientTs'] as String),
      serverTs: json['serverTs'] != null ? DateTime.parse(json['serverTs'] as String) : null,
      isDeleted: json['isDeleted'] as bool? ?? false,
      version: json['version'] as int? ?? 1,
    );
  }
}
