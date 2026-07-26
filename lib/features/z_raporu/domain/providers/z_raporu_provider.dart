import 'package:flutter_riverpod/legacy.dart';
import 'package:hive_ce/hive.dart';
import 'package:uuid/uuid.dart';
import 'package:lifeos/features/journal/journal_logic.dart';
import 'package:lifeos/features/z_raporu/domain/models/z_report_entry.dart';
import 'package:lifeos/features/z_raporu/domain/services/voice_recording_service.dart';

enum ZRaporuRecordingState {
  idle,
  initializing,
  recording,
  processing,
  done,
  error,
}

class ZRaporuState {
  final ZRaporuRecordingState recordingState;
  final List<ZReportEntry> previousReports;
  final ZReportEntry? lastResult;
  final String? errorMessage;
  final int recordingDuration; // in seconds
  final String currentTranscript;

  const ZRaporuState({
    this.recordingState = ZRaporuRecordingState.idle,
    this.previousReports = const [],
    this.lastResult,
    this.errorMessage,
    this.recordingDuration = 0,
    this.currentTranscript = '',
  });

  ZRaporuState copyWith({
    ZRaporuRecordingState? recordingState,
    List<ZReportEntry>? previousReports,
    ZReportEntry? lastResult,
    String? errorMessage,
    int? recordingDuration,
    String? currentTranscript,
  }) {
    return ZRaporuState(
      recordingState: recordingState ?? this.recordingState,
      previousReports: previousReports ?? this.previousReports,
      lastResult: lastResult ?? this.lastResult,
      errorMessage: errorMessage ?? this.errorMessage,
      recordingDuration: recordingDuration ?? this.recordingDuration,
      currentTranscript: currentTranscript ?? this.currentTranscript,
    );
  }
}

class ZRaporuNotifier extends StateNotifier<ZRaporuState> {
  static const String _boxName = 'z_raporu_entries';
  final VoiceRecordingService _voiceService = VoiceRecordingService();
  int _recordingStartTime = 0;

  ZRaporuNotifier() : super(const ZRaporuState()) {
    _initialize();
    _loadPreviousReports();
  }

  Future<void> _initialize() async {
    state = state.copyWith(recordingState: ZRaporuRecordingState.initializing);
    try {
      final initialized = await _voiceService.initialize();
      if (!initialized) {
        state = state.copyWith(
          recordingState: ZRaporuRecordingState.error,
          errorMessage: 'Ses tanima ozelligi yuklenemiyor',
        );
      } else {
        state = state.copyWith(recordingState: ZRaporuRecordingState.idle);
      }
    } catch (e) {
      state = state.copyWith(
        recordingState: ZRaporuRecordingState.error,
        errorMessage: 'Hata: $e',
      );
    }
  }

  Future<void> _ensureBoxOpen() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox<Map>(_boxName);
    }
  }

  Future<void> _loadPreviousReports() async {
    try {
      await _ensureBoxOpen();
      final box = Hive.box<Map>(_boxName);
      final reports = <ZReportEntry>[];

      for (final key in box.keys) {
        final data = box.get(key);
        if (data is Map) {
          final map = Map<String, dynamic>.from(data);
          reports.add(ZReportEntry.fromMap(map));
        }
      }

      // Sort by date descending
      reports.sort((a, b) => b.date.compareTo(a.date));

      state = state.copyWith(previousReports: reports);
    } catch (e) {
      // Silently fail, will start with empty list
    }
  }

  Future<void> startRecording() async {
    state = state.copyWith(
      recordingState: ZRaporuRecordingState.recording,
      recordingDuration: 0,
      currentTranscript: '',
    );
    _recordingStartTime = DateTime.now().millisecondsSinceEpoch;
    _voiceService.startListening();
  }

  Future<void> stopRecording() async {
    final transcript = await _voiceService.stopListening();
    final duration = (DateTime.now().millisecondsSinceEpoch - _recordingStartTime) ~/ 1000;

    state = state.copyWith(
      recordingState: ZRaporuRecordingState.idle,
      recordingDuration: duration,
      currentTranscript: transcript,
    );
  }

  Future<void> submitReport(String text) async {
    if (text.isEmpty) return;

    state = state.copyWith(recordingState: ZRaporuRecordingState.processing);

    try {
      // Process with Gemini
      final result = await ZReportProcessor.processZReport(text);

      // Extract domains from sentiment and habits
      final domains = _extractDomains(result);

      // Extract items
      final items = _extractItems(result, domains);

      // Create entry
      final entry = ZReportEntry(
        id: const Uuid().v4(),
        date: DateTime.now(),
        transcript: text,
        sentiment: result.sentiment,
        summary: result.summary,
        advice: result.advice,
        domains: domains,
        extractedItems: items,
        durationSeconds: state.recordingDuration,
      );

      // Save to Hive
      await _saveReportToHive(entry);

      // Update state
      final updatedReports = [entry, ...state.previousReports];
      state = state.copyWith(
        recordingState: ZRaporuRecordingState.done,
        lastResult: entry,
        previousReports: updatedReports,
        currentTranscript: '',
        recordingDuration: 0,
      );
    } catch (e) {
      state = state.copyWith(
        recordingState: ZRaporuRecordingState.error,
        errorMessage: 'Rapor isleniyor: $e',
      );
    }
  }

  /// v2 L-046: eski sürüm `catch { /* silently fail */ }` ile susuyordu —
  /// yorumu "rapor bellekte kalır" diyordu ama bellek uygulama kapanınca
  /// gider; kullanıcı raporunun kaydedildiğini sanıyordu. Artık istisna
  /// yukarı taşınır ve çağıran `recordingState: error` durumuna geçer.
  Future<void> _saveReportToHive(ZReportEntry entry) async {
    await _ensureBoxOpen();
    final box = Hive.box<Map>(_boxName);
    await box.put(entry.id, entry.toMap());
  }

  List<String> _extractDomains(ZReportResult result) {
    final domains = <String>{};

    // Add domain based on habits and keywords
    final text = result.summary.toLowerCase();

    if (text.contains('saglik') ||
        text.contains('kosus') ||
        text.contains('yoga') ||
        text.contains('egzersiz') ||
        text.contains('uyku')) {
      domains.add('Saglik');
    }

    if (text.contains('finans') ||
        text.contains('butce') ||
        text.contains('harcama') ||
        text.contains('tasarruf')) {
      domains.add('Finans');
    }

    if (text.contains('egitim') ||
        text.contains('kitap') ||
        text.contains('ders') ||
        text.contains('kurs') ||
        text.contains('ogrenme')) {
      domains.add('Egitim');
    }

    if (text.contains('yasam') ||
        text.contains('ruh hali') ||
        text.contains('duygu') ||
        text.contains('iliskileri')) {
      domains.add('Yasam');
    }

    // Fallback if no domains detected
    if (domains.isEmpty) {
      domains.add('Yasam');
    }

    return domains.toList();
  }

  List<ExtractedItem> _extractItems(ZReportResult result, List<String> domains) {
    final items = <ExtractedItem>[];

    // Add saved titles with detected domain
    for (final title in result.savedTitles) {
      final domain = domains.isNotEmpty ? domains.first : 'Yasam';
      items.add(ExtractedItem(domain: domain, value: title));
    }

    // Add habits detected
    for (final habit in result.habitsDetected) {
      var domain = 'Yasam';
      if (habit.toLowerCase().contains('kosus') ||
          habit.toLowerCase().contains('yoga') ||
          habit.toLowerCase().contains('egzersiz')) {
        domain = 'Saglik';
      } else if (habit.toLowerCase().contains('para') ||
          habit.toLowerCase().contains('harcama')) {
        domain = 'Finans';
      }
      items.add(ExtractedItem(domain: domain, value: habit));
    }

    return items;
  }

  void resetLastResult() {
    state = state.copyWith(lastResult: null);
  }

  @override
  void dispose() {
    _voiceService.dispose();
    super.dispose();
  }
}

final zRaporuProvider =
    StateNotifierProvider<ZRaporuNotifier, ZRaporuState>((ref) {
  return ZRaporuNotifier();
});
