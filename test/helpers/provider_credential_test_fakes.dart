import 'package:flutter/services.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';

final class MemoryProviderSecureStorageDriver
    implements ProviderSecureStorageDriver {
  MemoryProviderSecureStorageDriver({List<String>? events})
    : events = events ?? <String>[];

  final List<String> events;
  final values = <String, String>{};
  final calls = <String>[];
  String? failOperation;
  bool faultTriggered = false;
  String? failKey;
  int operationCount = 0;
  int? failOnOperation;
  String? failCallLabel;
  int failCallOccurrence = 1;
  String? triggeredCallLabel;
  final callOccurrences = <String, int>{};

  void _guard(String operation, String key) {
    final label = '$operation:$key';
    events.add('secure-$operation:$key');
    calls.add(label);
    operationCount++;
    final occurrence = (callOccurrences[label] ?? 0) + 1;
    callOccurrences[label] = occurrence;
    final exactCallFailure =
        failCallLabel == label && failCallOccurrence == occurrence;
    if ((failOperation == operation && (failKey == null || failKey == key)) ||
        failOnOperation == operationCount ||
        exactCallFailure) {
      faultTriggered = true;
      triggeredCallLabel = '$label#$occurrence';
      throw PlatformException(code: 'seeded_$operation');
    }
  }

  @override
  Future<String?> readRaw(String key) async {
    _guard('read', key);
    return values[key];
  }

  @override
  Future<void> writeRaw(String key, String value) async {
    _guard('write', key);
    values[key] = value;
  }

  @override
  Future<void> deleteRaw(String key) async {
    _guard('delete', key);
    values.remove(key);
  }

  @override
  Future<Map<String, String>> readAllRaw() async {
    _guard('readAll', '*');
    return Map.unmodifiable(values);
  }
}
