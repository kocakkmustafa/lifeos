/// L2-152 — binds the health read port of the source strip with the consent
/// of health data (the same gate as `health_integration_providers.dart`).
/// Bound at the start of the app ([startHealthReadPort], L2-154) behind
/// `kSourceStrip`; while the switch is off [HealthReadPorts.current] stays
/// null and the health sources answer unavailable.
library;

import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/data/sources/health_read_port.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/domain/sources/source_switch.dart';

/// What reads a provider: `Ref.read` and `WidgetRef.read` both are one.
typedef ProviderReader = T Function<T>(ProviderListenable<T> provider);

/// The platform of this device; null = no health source here.
HealthPlatform? healthPlatformHere({bool? ios, bool? android}) =>
    (ios ?? Platform.isIOS)
    ? HealthPlatform.appleHealth
    : (android ?? Platform.isAndroid)
    ? HealthPlatform.healthConnect
    : null;

/// The account whose health consent covers [owner] (`'acct:<id>'`); null
/// for a guest or anything else, whose health consent is always off.
String? healthConsentAccountOf(String owner) {
  if (!owner.startsWith('acct:')) return null;
  final id = owner.substring(5);
  return id.trim().isEmpty ? null : id;
}

/// Health consent of [owner]; null owner = the active account (only when
/// the platform is asked about access from the screen).
bool healthConsentOf(
  ConsentSnapshot consents,
  String? owner, {
  required String? activeAccount,
}) => consents.isGranted(
  ConsentPurpose.health,
  accountId: owner == null ? activeAccount : healthConsentAccountOf(owner),
);

/// The consent is read at every call, for the owner of the read: a
/// withdrawal stops the next call, and a read for one owner never rides on
/// the consent of whoever is signed in now.
HealthReadPort healthReadPortOf(Ref ref, {HealthPlatform? platform}) =>
    healthReadPortFrom(ref.read, platform: platform);

/// [healthReadPortOf] for any provider reader (the start screen's).
HealthReadPort healthReadPortFrom(
  ProviderReader read, {
  HealthPlatform? platform,
}) => PackageHealthReadPort(
  platform: platform ?? healthPlatformHere(),
  signedIn: () => read(consentAccountIdProvider) != null,
  consented: (owner) => healthConsentOf(
    read(consentSnapshotProvider),
    owner,
    activeAccount: read(consentAccountIdProvider),
  ),
);

void bindHealthReadPort(Ref ref) {
  HealthReadPorts.current = healthReadPortOf(ref);
}

/// The start's call (L2-154): binds the port only while [on] (the strip's
/// switch, off in release); off, the port stays unbound and no health
/// source reads. A refused source answers in the strip; the chat stays open.
void startHealthReadPort(
  ProviderReader read, {
  bool on = kSourceStrip,
  HealthPlatform? platform,
}) {
  if (!on) return;
  HealthReadPorts.current = healthReadPortFrom(read, platform: platform);
}
