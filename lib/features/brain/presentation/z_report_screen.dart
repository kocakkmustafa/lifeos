import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/shared/widgets/ai_text_sharing.dart';

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart'
    show openAppSettings;
import 'package:lifeos/features/brain/presentation/brain_privacy_boundary.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/z_report_pipeline.dart';
import 'package:lifeos/features/brain/integrations/capture_services.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/features/z_raporu/domain/services/voice_recording_service.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/brain/z-report` — akşam "günü kapat" yakalama ekranı (LifeOS v2 beyni).
///
/// Üç bölüm:
///  1. **Sesli rapor** — kayıt başlat/durdur ([audioCaptureServiceProvider]).
///     Durunca [LocalAiService.transcribe] transkripti DÜZENLENEBİLİR bir
///     TextField'a düşürür. Gemma native ses yoksa/boş dönerse (örn.
///     `standard` profilde — yalnız `full`/E4B native ses destekler), kayıtla
///     PARALEL dinleyen platform [VoiceRecordingService] (`speech_to_text`)
///     yedeğine düşer; o da boşsa mevcut metin korunur, kullanıcı elle yazar.
///     LocalAi and OS speech recognition are separate capabilities. OS speech
///     processing/network availability depends on the device and provider;
///     a locale match alone does not establish offline or language support.
///  2. **Yemek fotoğrafı** — çek/galeriden seç ([photoCaptureServiceProvider]),
///     küçük önizleme(ler). [LocalAiService.describeImage] stub'da boş → "AI
///     hazır olunca otomatik analiz" notu.
///  3. **Günü işle** — read-only preview; explicit save/undo follows review.
///     [BrainService.ingestZReport] prepares candidates;
///     varsa onay bekleyen metrikler gösterilir.
///
/// [BrainInsightsScreen] ile aynı iskelet: [LifePageScaffold] + [LifeTopBar],
/// async durumlar `setState` ile; renk/tipo yalnız tokens'tan. Beyin
/// domain/data mantığına DOKUNMAZ — yalnız facade'i (brainServiceProvider)
/// ve yakalama soyutlamalarını kullanır.
class ZReportScreen extends StatelessWidget {
  const ZReportScreen({
    super.key,
    this.createVoiceRecordingService,
    this.openSettings,
  });

  /// Seam for the "open settings" action shown after a mic permission denial.
  /// Defaults to `permission_handler`'s `openAppSettings`.
  final Future<bool> Function()? openSettings;

  /// Optional construction seam; each private subtree owns its service.
  final VoiceRecordingService Function()? createVoiceRecordingService;

  @override
  Widget build(BuildContext context) => BrainPrivacyBoundary(
    child: _ZReportBody(
      createVoiceRecordingService: createVoiceRecordingService,
      openSettings: openSettings,
    ),
  );
}

class _ZReportBody extends ConsumerStatefulWidget {
  const _ZReportBody({this.createVoiceRecordingService, this.openSettings});

  final VoiceRecordingService Function()? createVoiceRecordingService;
  final Future<bool> Function()? openSettings;

  @override
  ConsumerState<_ZReportBody> createState() => _ZReportScreenState();
}

// A lease is local to ZReport consumers of this exact capture handle. Keep it
// through a pending start and reuse one stop Future; late cleanup must never
// stop a newer screen's recording. Native stop failures retain ownership.
class _ZReportAudioLease {
  _ZReportAudioLease(this.audio);
  final AudioCaptureService audio;
  Future<String?>? stopping;
}

class _ZReportScreenState extends ConsumerState<_ZReportBody>
    with BrainPrivateState {
  final TextEditingController _transcriptCtrl = TextEditingController();

  /// Seçilen/çekilen yemek fotoğrafı dosya yolları (birden çok eklenebilir).
  final List<String> _photoPaths = <String>[];

  /// Fotoğraf eklendi ama cihaz-içi AI hiçbirini açıklayamadı (model yok /
  /// çok-modlu değil). Ekran bunu açıkça söyler — sessizce yutmaz.
  bool _photosNotAnalyzed = false;

  /// Mikrofon açılamadı (izin yok / plugin yok) — kayıt göstergesi YANMAZ ve
  /// kullanıcıya elle yazabileceği söylenir.
  bool _micFailed = false;
  bool _micDenied = false;

  /// Fotoğraflar bu turda AI'a verildi mi (açıklamalar transkripte eklendi).
  /// İkinci basışta yeniden açıklanmaz — kullanıcı metni onaylamış olur.
  bool _photosDescribed = false;

  /// Bazı fotoğraflar açıklanamadı (hepsi değil) — kısmi başarısızlık da
  /// sessizce yutulmamalı.
  bool _photosPartlyFailed = false;

  /// Platform `speech_to_text` yedeği — [LocalAiService.transcribe] (Gemma
  /// native ses) boş dönerse (örn. `standard` profilde native ses yok)
  /// devreye girer. Kayıtla PARALEL dinler; kendi try/catch'iyle sessizce
  /// düşer, hiçbir yolu bloklamaz.
  late final VoiceRecordingService _sttFallback =
      widget.createVoiceRecordingService?.call() ?? VoiceRecordingService();

  int _recordingAttempt = 0;
  bool _startingRecording = false;
  static final Expando<_ZReportAudioLease> _audioOwners =
      Expando<_ZReportAudioLease>('z-report-audio-owner');
  _ZReportAudioLease? _recordingAudioLease;
  bool _recording = false;
  // Keep the capture's language stable if the UI locale changes mid-recording.
  String? _recordingLanguageTag;
  bool _transcribing = false;
  bool _ingesting = false;

  /// Son işleme sonucu (null = henüz işlenmedi).
  ZReportResult? _result;
  final Set<String> _selected = {};
  ZReportCommit? _saved;
  BrainService? _reviewOwner;
  BrainService? _savedOwner;
  bool _reviewFailed = false;
  bool _undone = false;

  @override
  void initState() {
    super.initState();
    _transcriptCtrl.addListener(() {
      if (_result != null && brainIsCurrent) {
        _reviewOwner?.discardZReport(_result!);
        setState(() {
          _result = null;
          _selected.clear();
        });
      }
    });
  }

  Future<void> _confirmReview() async {
    final preview = _result;
    if (_ingesting ||
        _recording ||
        _transcribing ||
        !brainIsCurrent ||
        preview == null ||
        _selected.isEmpty) {
      return;
    }
    final BrainService service =
        _reviewOwner ?? ref.read<BrainService>(brainServiceProvider);
    setState(() {
      _ingesting = true;
      _reviewFailed = false;
    });
    try {
      final receipt = await service.confirmZReport(preview, _selected);
      if (!brainIsCurrent) return;
      setState(() {
        _saved = receipt;
        _savedOwner = service;
        _result = null;
        _selected.clear();
        _undone = false;
      });
    } catch (_) {
      if (!brainIsCurrent) return;
      setState(() {
        _reviewFailed = true;
      });
    } finally {
      if (brainIsCurrent) {
        setState(() {
          _ingesting = false;
        });
      }
    }
  }

  Future<void> _undoReview() async {
    final receipt = _saved;
    if (_ingesting || !brainIsCurrent || receipt == null) return;
    final BrainService service =
        _savedOwner ?? ref.read<BrainService>(brainServiceProvider);
    setState(() {
      _ingesting = true;
      _reviewFailed = false;
    });
    try {
      await service.undoZReport(receipt);
      if (!brainIsCurrent) return;
      setState(() {
        _saved = null;
        _result = null;
        _selected.clear();
        _undone = true;
      });
    } catch (_) {
      if (!brainIsCurrent) return;
      setState(() {
        _reviewFailed = true;
      });
    } finally {
      if (brainIsCurrent) {
        setState(() {
          _ingesting = false;
        });
      }
    }
  }

  /// İşleme boş transkript+foto nedeniyle atlandıysa nazik bilgi.
  bool _emptyNote = false;

  @override
  void dispose() {
    final startPending = _startingRecording;
    _recordingAttempt++; // Revoke delayed audio/model/permission continuations.
    _startingRecording = false;
    _recording = false;
    _recordingLanguageTag = null;
    final lease = _recordingAudioLease;
    _recordingAudioLease = null;
    // A pending start owns cleanup after its Future settles. Releasing early
    // would let another screen start before the old microphone request ends.
    if (lease != null && !startPending) {
      unawaited(_stopAudioBestEffort(lease));
    }
    if (_result != null) _reviewOwner?.discardZReport(_result!);
    _transcriptCtrl.dispose();
    unawaited(_sttFallback.dispose());
    super.dispose();
  }

  // ── Sesli rapor ────────────────────────────────────────────────────
  bool _attemptIsCurrent(int attempt) =>
      brainIsCurrent && attempt == _recordingAttempt;

  bool _mayStartSpeech(int attempt) => _attemptIsCurrent(attempt) && _recording;

  Future<String?> _stopOwnedAudio(_ZReportAudioLease lease) {
    if (!identical(_audioOwners[lease.audio], lease)) {
      return Future<String?>.value(null);
    }
    return lease.stopping ??= _performOwnedAudioStop(lease);
  }

  Future<String?> _performOwnedAudioStop(_ZReportAudioLease lease) async {
    final path = await lease.audio.stop();
    if (identical(_audioOwners[lease.audio], lease)) {
      _audioOwners[lease.audio] = null;
    }
    if (identical(_recordingAudioLease, lease)) _recordingAudioLease = null;
    return path;
  }

  Future<void> _stopAudioBestEffort(_ZReportAudioLease lease) async {
    try {
      await _stopOwnedAudio(lease);
    } catch (_) {
      // Keep the lease on failure: a new screen must not reuse uncertain
      // capture ownership. Physical cancellation is not proven. No raw log.
    }
  }

  Future<String> _stopSpeechBestEffort() async {
    try {
      return await _sttFallback.stopListening();
    } catch (_) {
      return '';
    }
  }

  Future<void> _toggleRecording() async {
    if (!brainIsCurrent || _ingesting || _transcribing || _startingRecording) {
      return;
    }
    final appLanguageTag = _recording
        ? (_recordingLanguageTag ??
              Localizations.localeOf(context).toLanguageTag())
        : Localizations.localeOf(context).toLanguageTag();
    final AudioCaptureService audio =
        _recordingAudioLease?.audio ??
        ref.read<AudioCaptureService>(audioCaptureServiceProvider);
    if (_recording) {
      final attempt = ++_recordingAttempt; // Invalidate start before any await.
      setState(() {
        _recording = false;
        _recordingLanguageTag = null;
        _transcribing = true;
      });
      // Invalidate the speech wrapper immediately, even if audio.stop is slow.
      // The helper handles rejection now, before this Future is awaited below.
      final stoppedSpeech = _stopSpeechBestEffort();
      String? path;
      try {
        path = await _stopOwnedAudio(_recordingAudioLease!);
      } catch (_) {
        path = null; // Retain uncertain ownership; no native success claim.
      }
      if (!_attemptIsCurrent(attempt)) return;
      final fallbackText = await stoppedSpeech;
      if (!_attemptIsCurrent(attempt)) return;
      String text = '';
      if (path != null && path.isNotEmpty) {
        try {
          // A BCP47 model hint; independent of native recognizer capability.
          text = await ref
              .read(localAiServiceProvider)
              .transcribe(path, locale: appLanguageTag);
        } catch (_) {
          text = '';
        }
      }
      if (text.trim().isEmpty && fallbackText.trim().isNotEmpty) {
        text = fallbackText;
      }
      if (!_attemptIsCurrent(attempt)) return;
      setState(() {
        _transcribing = false;
        if (text.trim().isNotEmpty) {
          final existing = _transcriptCtrl.text.trim();
          _transcriptCtrl.text = existing.isEmpty ? text : '$existing\n$text';
        }
      });
    } else {
      if (_audioOwners[audio] != null) {
        setState(() => _micFailed = true);
        return;
      }
      final lease = _ZReportAudioLease(audio);
      _audioOwners[audio] = lease;
      _recordingAudioLease = lease;
      final attempt = ++_recordingAttempt;
      // Set the gate synchronously: two callbacks before the next frame must
      // not both enter audio.start while its permission/start Future is held.
      setState(() => _startingRecording = true);
      var micStarted = false;
      var micDenied = false;
      try {
        await audio.start();
        // start() swallows a permission denial (no-op, no throw): only a
        // recorder that is really recording counts as started.
        micStarted = await audio.isRecording();
        if (!micStarted && _attemptIsCurrent(attempt)) {
          micDenied = !await audio.isAvailable();
        }
      } catch (_) {
        micStarted = false;
      }
      if (!_attemptIsCurrent(attempt)) {
        // The captured handle can finish starting after this screen is gone.
        // Stop is best-effort, not evidence of successful native cancellation.
        await _stopAudioBestEffort(lease);
        return;
      }
      if (!micStarted) {
        await _stopAudioBestEffort(lease);
        if (!_attemptIsCurrent(attempt)) return;
        setState(() {
          _startingRecording = false;
          _micFailed = true;
          _micDenied = micDenied;
        });
        return;
      }
      setState(() {
        _startingRecording = false;
        _micFailed = false;
        _micDenied = false;
        _recording = true;
        _recordingLanguageTag = appLanguageTag;
      });
      try {
        final activeModel = await ref
            .read(localAiServiceProvider)
            .activeModel();
        if (!_mayStartSpeech(attempt)) return;
        if (!activeModel.capabilities.contains(AiCapability.transcribe)) {
          final initialized = await _sttFallback.initialize();
          if (!_mayStartSpeech(attempt)) return;
          if (initialized) {
            await _sttFallback.startListening(localeId: appLanguageTag);
          }
        }
      } catch (_) {
        // Manual entry survives provider/model failures; no native guarantee.
      }
    }
  }

  // ── Yemek fotoğrafı ────────────────────────────────────────────────
  Future<void> _addPhoto({required bool fromGallery}) async {
    final photo = ref.read(photoCaptureServiceProvider);
    String? path;
    try {
      path = fromGallery
          ? await photo.pickFromGallery()
          : await photo.takePhoto();
    } catch (_) {
      path = null;
    }
    if (!brainIsCurrent) return;
    if (path != null && path.isNotEmpty) {
      setState(() => _photoPaths.add(path!));
    }
  }

  void _removePhoto(int index) {
    setState(() => _photoPaths.removeAt(index));
  }

  // ── Günü işle ──────────────────────────────────────────────────────
  Future<void> _ingest() async {
    if (_ingesting ||
        _startingRecording ||
        _recording ||
        _transcribing ||
        !brainIsCurrent) {
      return;
    }
    if (_result != null) _reviewOwner?.discardZReport(_result!);
    final transcript = _transcriptCtrl.text.trim();
    final photoPrompt = AppLocalizations.of(context)!.brainZReportPhotoPrompt;
    FocusScope.of(context).unfocus();

    // Hiç girdi yoksa (ne metin ne foto) → nazik bilgi, beyne dokunma.
    if (transcript.isEmpty && _photoPaths.isEmpty) {
      setState(() {
        _emptyNote = true;
        _result = null;
      });
      return;
    }

    // Owner rule 2026-10-23: AI is offered only while the provider is live
    // (entry points are hidden otherwise); the server then decides the
    // trial/subscription and entitlement_required opens the paywall below.
    final aiAvailable = await ref.read(aiAvailableProvider.future);
    if (!mounted) return;
    if (!aiAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            aiGatewayMessage(AppLocalizations.of(context)!, 'unavailable'),
          ),
        ),
      );
      return;
    }

    setState(() {
      _ingesting = true;
      _emptyNote = false;
      _reviewFailed = false;
      _undone = false;
      _selected.clear();
      _result = null;
    });

    ZReportResult? result;
    var describedPhotos = 0;
    try {
      final now = DateTime.now();
      final day = DateTime(now.year, now.month, now.day);

      // v2 L-029(b) — fotoğraflar eskiden HİÇBİR yere gitmiyordu:
      // `describeImage()`'ın kod tabanında 0 çağrısı vardı, `_photoPaths`
      // yalnız boşluk kontrolünde kullanılıyordu; buna rağmen arayüz "AI
      // hazır olunca otomatik analiz edilir" diyordu.
      //
      // DENETİM DÜZELTMESİ (onaysız yazım): açıklamayı doğrudan beyne
      // göndermek, kullanıcının HİÇ GÖRMEDİĞİ bir model metninden kalıcı
      // hücre üretmek olurdu — L3 hızlı-kayıt akışının zorunlu onay-sheet'i
      // ile açık çelişki. Bunun yerine açıklama, kullanıcının kendi
      // DÜZENLENEBİLİR transkript alanına eklenir: ne yazıldığını görür,
      // silebilir/düzeltebilir, işlemeyi kendisi tetikler.
      if (_photoPaths.isNotEmpty && !_photosDescribed) {
        final ai = ref.read(localAiServiceProvider);
        final descriptions = <String>[];
        var failed = 0;
        for (final path in _photoPaths) {
          try {
            final desc = await ai.describeImage(path, photoPrompt);
            if (!brainIsCurrent) return;
            if (desc.trim().isNotEmpty) {
              descriptions.add(desc.trim());
            } else {
              failed++;
            }
          } catch (_) {
            failed++;
          }
        }
        describedPhotos = descriptions.length;
        if (!brainIsCurrent) return;
        if (descriptions.isNotEmpty) {
          final existing = _transcriptCtrl.text.trim();
          _transcriptCtrl.text = [
            existing,
            ...descriptions,
          ].where((s) => s.isNotEmpty).join('\n');
        }
        setState(() {
          _ingesting = false;
          _photosDescribed = true;
          _photosNotAnalyzed = descriptions.isEmpty;
          _photosPartlyFailed = descriptions.isNotEmpty && failed > 0;
        });
        // Kullanıcı metni görüp onaylasın diye BURADA duruyoruz; işlemeyi
        // yeniden "Günü beyne işle"ye basarak kendisi başlatır.
        return;
      }

      if (transcript.isEmpty) {
        result = const ZReportResult(cells: [], needsConfirmation: []);
      } else {
        final service = ref.read(brainServiceProvider);
        _reviewOwner = service;
        if (service.gateway != null) {
          final sharing = await requestAiTextSharing(
            context,
            ref,
            AiTextTask.metricsExtract,
            transcript,
          );
          if (!brainIsCurrent) return;
          if (sharing == null) {
            setState(() => _ingesting = false);
            return;
          }
          result = await service.ingestZReportApproved(
            transcript,
            day: day,
            sharing: sharing,
          );
        } else {
          result = await service.ingestZReport(transcript, day: day);
        }
      }
    } on AiGatewayException catch (e) {
      if (!mounted) return;
      if (!brainIsCurrent) return;
      setState(() => _ingesting = false);
      if (e.code == 'entitlement_required') {
        await showPaywall(
          context,
          contextLabel: AppLocalizations.of(context)!.paywallLabelZReport,
        );
        return; // Transcript kept; nothing was sent to a model or saved.
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            aiGatewayMessage(AppLocalizations.of(context)!, e.code),
          ),
        ),
      );
      return; // Preserve the editable transcript; quota/network failure saved nothing.
    } catch (_) {
      // Beyin patlamaz: hata = boş sonuç (model yok / çıkarım başarısız).
      result = const ZReportResult(cells: [], needsConfirmation: []);
    }
    if (!brainIsCurrent) return;
    setState(() {
      _ingesting = false;
      _result = result;
      _selected.addAll(
        result?.cells
                .where(
                  (c) =>
                      result!.canSave(c) &&
                      !result.needsConfirmation.contains(c.kind),
                )
                .map((c) => c.id) ??
            <String>[],
      );
      // Fotoğraf var ama hiçbiri açıklanamadıysa kullanıcı bunu BİLMELİ.
      _photosNotAnalyzed = _photoPaths.isNotEmpty && describedPhotos == 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.brainZReportTopBar,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: [
          Text(
            AppLocalizations.of(context)!.brainZReportTitle,
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: 6),
          Text(
            AppLocalizations.of(context)!.brainZReportSubtitle,
            style: LifeType.caption(context),
          ),
          const SizedBox(height: LifeTokens.space6),

          // ── 1. Sesli rapor ─────────────────────────────────────────
          Text(
            AppLocalizations.of(context)!.brainZReportVoiceSection,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space3),
          Text(
            AppLocalizations.of(context)!.brainZReportVoiceDesc,
            style: LifeType.caption(context),
          ),
          const SizedBox(height: LifeTokens.space3),
          Text(
            AppLocalizations.of(context)!.legalPrivacyS4P2,
            style: LifeType.caption(context),
          ),
          const SizedBox(height: LifeTokens.space3),
          _RecordControl(
            recording: _recording,
            transcribing: _transcribing,
            onTap:
                !_startingRecording &&
                    !_ingesting &&
                    (_recording || !_transcribing)
                ? _toggleRecording
                : null,
          ),
          const SizedBox(height: LifeTokens.space3),
          _TranscriptField(
            controller: _transcriptCtrl,
            enabled: !_transcribing && !_ingesting,
          ),

          const SizedBox(height: LifeTokens.space6),

          // ── 2. Yemek fotoğrafı ─────────────────────────────────────
          Text(
            AppLocalizations.of(context)!.brainZReportFoodSection,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space3),
          Text(
            AppLocalizations.of(context)!.brainZReportFoodDesc,
            style: LifeType.caption(context),
          ),
          const SizedBox(height: LifeTokens.space3),
          Row(
            children: [
              Expanded(
                child: LifeButton.ghost(
                  label: AppLocalizations.of(context)!.brainZReportTakePhoto,
                  icon: Icons.photo_camera_outlined,
                  onPressed: _ingesting
                      ? null
                      : () => _addPhoto(fromGallery: false),
                ),
              ),
              const SizedBox(width: LifeTokens.space3),
              Expanded(
                child: LifeButton.ghost(
                  label: AppLocalizations.of(context)!.brainZReportPickGallery,
                  icon: Icons.photo_library_outlined,
                  onPressed: _ingesting
                      ? null
                      : () => _addPhoto(fromGallery: true),
                ),
              ),
            ],
          ),
          if (_micFailed) ...[
            const SizedBox(height: LifeTokens.space3),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: LifePalette.of(context).bgInset,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: LifePalette.of(context).warning),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _micDenied
                        ? AppLocalizations.of(context)!.brainZReportMicDenied
                        : AppLocalizations.of(context)!.brainZReportMicFailed,
                    style: LifeType.caption(context),
                  ),
                  if (_micDenied)
                    LifeButton.ghost(
                      label: AppLocalizations.of(
                        context,
                      )!.brainZReportMicOpenSettings,
                      icon: Icons.settings_outlined,
                      onPressed: () {
                        final open = widget.openSettings ?? openAppSettings;
                        unawaited(open().catchError((_) => false));
                      },
                    ),
                ],
              ),
            ),
          ],
          if (_photosPartlyFailed) ...[
            const SizedBox(height: LifeTokens.space3),
            Text(
              AppLocalizations.of(context)!.brainZReportPhotosPartlyAnalyzed,
              style: LifeType.caption(context),
            ),
          ],
          if (_photosNotAnalyzed) ...[
            const SizedBox(height: LifeTokens.space3),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: LifePalette.of(context).bgInset,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: LifePalette.of(context).warning),
              ),
              child: Text(
                AppLocalizations.of(context)!.brainZReportPhotosNotAnalyzed,
                style: LifeType.caption(context),
              ),
            ),
          ],
          if (_photoPaths.isNotEmpty) ...[
            const SizedBox(height: LifeTokens.space3),
            _PhotoStrip(paths: _photoPaths, onRemove: _removePhoto),
            // v2 AI şeffaflığı (denetim 2026-07-29): bu satır KOŞULSUZ
            // "AI hazır olunca otomatik analiz edilir" diyordu — analiz
            // yapıldıktan (ya da başarısız olduktan) SONRA bile. Kullanıcı
            // üstteki "zaten analiz edildi" kartıyla bu ileri-zaman cümlesini
            // aynı anda görebiliyordu. Artık yalnız GERÇEKTEN bekleyen bir
            // analiz varken görünür.
            if (!_photosDescribed) ...[
              const SizedBox(height: LifeTokens.space2),
              Text(
                AppLocalizations.of(context)!.brainZReportAutoAnalyzed,
                style: LifeType.caption(context).copyWith(
                  fontSize: 12,
                  color: LifePalette.of(context).inkTertiary,
                ),
              ),
            ],
          ],

          const SizedBox(height: LifeTokens.space6),

          // ── 3. Günü işle ───────────────────────────────────────────
          Text(
            AppLocalizations.of(context)!.brainZReportProcessSection,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space3),
          SizedBox(
            width: double.infinity,
            child: LifeButton.accent(
              label: _ingesting
                  ? AppLocalizations.of(context)!.brainZReportProcessing
                  : AppLocalizations.of(context)!.brainZReportTitle,
              icon: Icons.auto_awesome,
              onPressed:
                  _ingesting ||
                      _startingRecording ||
                      _recording ||
                      _transcribing
                  ? null
                  : _ingest,
            ),
          ),
          if (_ingesting) ...[
            const SizedBox(height: LifeTokens.space4),
            const Center(child: CircularProgressIndicator()),
          ],
          if (_emptyNote) ...[
            const SizedBox(height: LifeTokens.space4),
            _InfoCard(
              icon: Icons.edit_note_outlined,
              message: AppLocalizations.of(context)!.brainZReportEmptyNote,
            ),
          ],
          if (_result != null) ...[
            const SizedBox(height: LifeTokens.space4),
            _ResultView(
              result: _result!,
              selected: _selected,
              busy: _ingesting || _recording || _transcribing,
              onToggle: (id) => setState(() {
                if (!_selected.add(id)) _selected.remove(id);
              }),
              onConfirm: _confirmReview,
              onDiscard: () => setState(() {
                _reviewOwner?.discardZReport(_result!);
                _result = null;
                _selected.clear();
              }),
            ),
          ],

          if (_saved != null) ...[
            const SizedBox(height: LifeTokens.space4),
            _InfoCard(
              icon: Icons.check_circle_outline,
              message: AppLocalizations.of(
                context,
              )!.brainZReportResultProcessed(_saved!.batch.cells.length),
            ),
            Text(AppLocalizations.of(context)!.brainZReportUndoScope),
            LifeButton(
              label: AppLocalizations.of(context)!.brainZReportUndoSaved,
              icon: Icons.undo,
              onPressed: _ingesting ? null : _undoReview,
            ),
          ],
          if (_reviewFailed)
            _InfoCard(
              icon: Icons.warning_amber,
              message: AppLocalizations.of(context)!.brainZReportReviewFailed,
            ),
          if (_undone)
            _InfoCard(
              icon: Icons.undo,
              message: AppLocalizations.of(context)!.brainZReportSaveUndone,
            ),

          // ── Disclaimer dipnotu ─────────────────────────────────────
          const SizedBox(height: LifeTokens.space7),
          Container(
            padding: const EdgeInsets.only(top: 16),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: LifePalette.of(context).line),
              ),
            ),
            child: Text(
              AppLocalizations.of(context)!.brainZReportDisclaimer,
              style: LifeType.caption(context).copyWith(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kayıt başlat/durdur kontrolü — kayıt halindeyken kırmızı pulse göstergesi.
class _RecordControl extends StatelessWidget {
  const _RecordControl({
    required this.recording,
    required this.transcribing,
    required this.onTap,
  });

  final bool recording;
  final bool transcribing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final String label;
    if (transcribing) {
      label = AppLocalizations.of(context)!.brainZReportTranscribing;
    } else if (recording) {
      label = AppLocalizations.of(context)!.brainZReportStopRecording;
    } else {
      label = AppLocalizations.of(context)!.brainZReportStartRecording;
    }

    return Row(
      children: [
        Expanded(
          child: LifeButton(
            label: label,
            icon: recording ? Icons.stop_rounded : Icons.mic_none_rounded,
            style: recording ? LifeButtonStyle.accent : LifeButtonStyle.primary,
            onPressed: transcribing ? null : onTap,
          ),
        ),
        if (recording) ...[
          const SizedBox(width: LifeTokens.space4),
          const _RecordingPulse(),
        ] else if (transcribing) ...[
          const SizedBox(width: LifeTokens.space4),
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ],
      ],
    );
  }
}

/// Kayıt sırasında pulse eden kırmızı nokta + "Kaydediliyor" etiketi.
class _RecordingPulse extends StatefulWidget {
  const _RecordingPulse();

  @override
  State<_RecordingPulse> createState() => _RecordingPulseState();
}

class _RecordingPulseState extends State<_RecordingPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FadeTransition(
          opacity: Tween<double>(begin: 0.35, end: 1).animate(_ctrl),
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: LifePalette.of(context).danger,
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          AppLocalizations.of(context)!.brainZReportRecordingPulse,
          style: LifeType.caption(
            context,
          ).copyWith(fontSize: 12, color: LifePalette.of(context).danger),
        ),
      ],
    );
  }
}

/// Düzenlenebilir transkript alanı — bgInset, hairline, çok satırlı.
class _TranscriptField extends StatelessWidget {
  const _TranscriptField({required this.controller, required this.enabled});

  final TextEditingController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      minLines: 3,
      maxLines: 8,
      keyboardType: TextInputType.multiline,
      style: LifeType.body(context).copyWith(fontSize: 15),
      decoration: InputDecoration(
        hintText: AppLocalizations.of(context)!.brainZReportTranscriptHint,
        hintStyle: LifeType.body(
          context,
        ).copyWith(fontSize: 15, color: LifePalette.of(context).inkTertiary),
        filled: true,
        fillColor: LifePalette.of(context).bgInset,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
          borderSide: BorderSide(color: LifePalette.of(context).line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
          borderSide: BorderSide(color: LifePalette.of(context).line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
          borderSide: BorderSide(color: LifePalette.of(context).accent),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
          borderSide: BorderSide(color: LifePalette.of(context).line),
        ),
      ),
    );
  }
}

/// Eklenen yemek fotoğraflarının yatay şeridi — küçük önizleme + kaldır.
class _PhotoStrip extends StatelessWidget {
  const _PhotoStrip({required this.paths, required this.onRemove});

  final List<String> paths;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: paths.length,
        separatorBuilder: (_, _) => const SizedBox(width: LifeTokens.space2),
        itemBuilder: (context, i) =>
            _PhotoThumb(path: paths[i], onRemove: () => onRemove(i)),
      ),
    );
  }
}

class _PhotoThumb extends StatelessWidget {
  const _PhotoThumb({required this.path, required this.onRemove});

  final String path;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 84,
          height: 84,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: LifePalette.of(context).bgInset,
            borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
            border: Border.all(color: LifePalette.of(context).line),
          ),
          child: Image.file(
            File(path),
            fit: BoxFit.cover,
            // Dosya yoksa/okunamazsa (test/fake path) zarif düş — patlamaz.
            errorBuilder: (context, error, stack) => Center(
              child: Icon(
                Icons.restaurant_outlined,
                size: 22,
                color: LifePalette.of(context).inkTertiary,
              ),
            ),
          ),
        ),
        Positioned(
          top: 2,
          right: 2,
          child: InkWell(
            onTap: onRemove,
            borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: LifePalette.of(context).inkPrimary,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close,
                size: 12,
                color: LifePalette.of(context).bgPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// İşleme sonucu — oluşan hücre sayısı + (varsa) onay bekleyen metrikler.
class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.result,
    required this.selected,
    required this.busy,
    required this.onToggle,
    required this.onConfirm,
    required this.onDiscard,
  });
  final ZReportResult result;
  final Set<String> selected;
  final bool busy;
  final ValueChanged<String> onToggle;
  final VoidCallback onConfirm;
  final VoidCallback onDiscard;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (result.cells.isEmpty && result.rejected.isEmpty) {
      return _InfoCard(
        icon: Icons.cloud_download_outlined,
        message: l10n.brainZReportNoMetrics,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.brainZReportPreviewTitle, style: LifeType.h2(context)),
        Text(l10n.brainZReportPreviewBody),
        for (final cell in result.cells) ...[
          Material(
            color: Colors.transparent,
            child: CheckboxListTile(
              value: selected.contains(cell.id),
              onChanged: busy || !result.canSave(cell)
                  ? null
                  : (_) => onToggle(cell.id),
              title: Text(_labelFor(cell)),
              subtitle: Text(_valueFor(cell)),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ),
          if (!result.canSave(cell)) ...[
            Text(l10n.brainZReportAlreadyRecorded),
            for (final existing in result.existing[cell.kind]!)
              MetricRow(label: _labelFor(existing), value: _valueFor(existing)),
          ],
        ],
        if (result.needsConfirmation.isNotEmpty)
          Text(
            l10n.brainZReportNeedsConfirmation(
              result.needsConfirmation.join(', '),
            ),
          ),
        if (result.rejected.isNotEmpty) Text(l10n.brainZReportRejected),
        LifeButton.accent(
          label: l10n.brainZReportConfirmSelected,
          icon: Icons.check,
          onPressed: busy || selected.isEmpty ? null : onConfirm,
        ),
        LifeButton(
          label: l10n.brainZReportDiscardPreview,
          icon: Icons.close,
          onPressed: busy ? null : onDiscard,
        ),
      ],
    );
  }

  String _labelFor(Cell cell) {
    final label = cell.label.trim();
    return label.isEmpty ? cell.kind : label;
  }

  String _valueFor(Cell cell) {
    final value = cell.data['value'];
    final unit = cell.data['unit'];
    final unitStr = (unit is String && unit.isNotEmpty) ? ' $unit' : '';
    if (value is num && value.isFinite && value.abs() <= 9007199254740991) {
      // Tam sayıyı süssüz göster (2.0 → "2"), ondalığı 1 hane.
      final asInt = value.truncateToDouble() == value;
      final num shown = asInt ? value.toInt() : value;
      return '$shown$unitStr';
    }
    return '${value ?? '—'}$unitStr';
  }
}

/// Bilgilendirici kart (boş girdi / model yok) — bgInset, tertiary ikon.
class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: LifePalette.of(context).inkTertiary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifePalette.of(context).inkSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
