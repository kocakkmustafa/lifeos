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

/// The consent is read at every call: a withdrawal stops the next one.
HealthReadPort healthReadPortOf(Ref ref, {HealthPlatform? platform}) =>
    PackageHealthReadPort(
      platform: platform ?? healthPlatformHere(),
      consented: () => ref
          .read(consentSnapshotProvider)
          .isGranted(
            ConsentPurpose.health,
            accountId: ref.read(consentAccountIdProvider),
          ),
    );

void bindHealthReadPort(Ref ref) {
  HealthReadPorts.current = healthReadPortOf(ref);
}
