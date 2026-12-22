import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:lifeos/core/transfer/transfer_restore_service.dart';
import 'package:lifeos/features/transfer/transfer_actions.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Ekran testleri için sahte eylemler: gerçek dosya/anahtar/paylaşım yok.
class FakeTransferActions implements TransferActions {
  FakeTransferActions({
    this.package,
    this.createError,
    this.restoreResult,
    this.restoreError,
    this.picked,
    this.shareError,
    this.pendingResume = false,
  });

  TransferPackage? package;
  Object? createError;
  TransferRestoreResult? restoreResult;
  Object? restoreError;
  File? picked;

  /// Verilirse seçici / geri yükleme bunlar tamamlanana dek açık kalır.
  Completer<File?>? pickGate;
  Completer<void>? restoreGate;
  Object? shareError;
  bool pendingResume;

  int created = 0;
  int shared = 0;
  int discarded = 0;
  int abandoned = 0;
  final restoreCalls = <(String, String)>[];

  @override
  Future<TransferPackage> createPackage() async {
    created++;
    final error = createError;
    if (error != null) throw error;
    return package!;
  }

  @override
  Future<void> share(File file, {Rect? origin}) async {
    shared++;
    final error = shareError;
    if (error != null) throw error;
  }

  @override
  Future<File?> pickPackageFile() async =>
      pickGate == null ? picked : await pickGate!.future;

  @override
  Future<void> discardOutput() async => discarded++;

  @override
  Future<TransferRestoreResult?> restore(File package, String codeText) async {
    restoreCalls.add((package.path, codeText));
    await restoreGate?.future;
    final error = restoreError;
    if (error != null) throw error;
    return restoreResult;
  }

  @override
  Future<void> abandonPending() async => abandoned++;

  @override
  Future<bool> hasPendingResume() async => pendingResume;
}

Widget transferHost(
  Widget child, {
  required TransferActions actions,
  Locale locale = const Locale('en'),
  List<Override> overrides = const [],
}) => ProviderScope(
  overrides: [transferActionsProvider.overrideWithValue(actions), ...overrides],
  child: MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: child,
  ),
);
