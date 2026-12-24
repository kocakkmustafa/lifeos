import 'package:flutter/services.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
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

final class FakeProviderCredentialVerifier
    implements ProviderCredentialVerifier {
  bool offline = false;
  bool reject = false;
  final calls = <ProviderId>[];

  @override
  Future<void> verify(ProviderId provider, ProviderSecret secret) async {
    calls.add(provider);
    if (offline) {
      throw const ProviderVerificationFailure(
        ProviderVerificationFailureKind.transportUnavailable,
      );
    }
    if (reject) throw const ProviderVerificationRejected('rejected');
  }
}

final class MemoryProviderBindingLedger implements ProviderBindingLedger {
  MemoryProviderBindingLedger({List<String>? events})
    : events = events ?? <String>[];

  final List<String> events;
  String? currentBinding;
  final denied = <ProviderId, bool>{};
  final calls = <String>[];
  String? failOperation;
  bool faultTriggered = false;

  void _guard(String operation, [ProviderId? provider]) {
    final label = provider == null ? operation : '$operation:${provider.name}';
    events.add('ledger-$label');
    calls.add(label);
    if (failOperation == operation) {
      faultTriggered = true;
      throw ProviderBindingUnavailable(operation);
    }
  }

  @override
  Future<String?> readCurrentBinding() async {
    _guard('readBinding');
    return currentBinding;
  }

  @override
  Future<List<String>> readBindings() async => [?await readCurrentBinding()];

  @override
  Future<void> writeCurrentBinding(String? value) async {
    _guard('writeBinding');
    currentBinding = value;
  }

  @override
  Future<bool> readDenied(ProviderId provider) async {
    _guard('readDeny', provider);
    return denied[provider] ?? false;
  }

  @override
  Future<void> writeDenied(ProviderId provider, bool value) async {
    _guard('writeDeny', provider);
    denied[provider] = value;
  }
}

final class CredentialFixture {
  CredentialFixture._(
    this.events,
    this.driver,
    this.storage,
    this.store,
    this.ledger,
    this.verifier,
    this.service,
  );

  factory CredentialFixture.onlineAccepted() => CredentialFixture._build();

  factory CredentialFixture.offline() {
    final fixture = CredentialFixture._build();
    fixture.verifier.offline = true;
    return fixture;
  }

  factory CredentialFixture._build() {
    final events = <String>[];
    final driver = MemoryProviderSecureStorageDriver(events: events);
    final storage = NamespacedProviderSecureStorage(driver);
    final store = SecureProviderCredentialStore(storage: storage);
    final ledger = MemoryProviderBindingLedger(events: events)
      ..currentBinding = 'local-binding-a';
    final verifier = FakeProviderCredentialVerifier();
    final service = ProviderCredentialService(
      store: store,
      ledger: ledger,
      verifier: verifier,
    );
    return CredentialFixture._(
      events,
      driver,
      storage,
      store,
      ledger,
      verifier,
      service,
    );
  }

  final List<String> events;
  final MemoryProviderSecureStorageDriver driver;
  final NamespacedProviderSecureStorage storage;
  final SecureProviderCredentialStore store;
  final MemoryProviderBindingLedger ledger;
  final FakeProviderCredentialVerifier verifier;
  final ProviderCredentialService service;

  Future<void> activate(ProviderId provider, String raw) =>
      service.replaceAndVerify(provider, raw);

  Future<String> resolveRaw(ProviderId provider) =>
      service.resolve(provider).then((secret) => secret.use((value) => value));
}
