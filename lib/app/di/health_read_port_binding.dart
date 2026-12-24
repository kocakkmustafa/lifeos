/// L2-152 — binds the health read port of the source strip with the consent
/// of health data (the same gate as `health_integration_providers.dart`).
/// Called where the strip is opened, when `kSourceStrip` opens; until then
/// [HealthReadPorts.current] stays null and the health sources answer
/// unavailable.
library;

import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/data/sources/health_read_port.dart';
import 'package:lifeos/domain/consent/consent.dart';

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
    PackageHealthReadPort(
      platform: platform ?? healthPlatformHere(),
      consented: (owner) => healthConsentOf(
        ref.read(consentSnapshotProvider),
        owner,
        activeAccount: ref.read(consentAccountIdProvider),
      ),
    );

void bindHealthReadPort(Ref ref) {
  HealthReadPorts.current = healthReadPortOf(ref);
}
