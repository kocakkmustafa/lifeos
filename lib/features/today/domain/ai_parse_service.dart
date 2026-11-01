import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';

/// Explicit text-sharing gateway in production; injected local fixtures remain
/// available to test offline compatibility. No direct provider HTTP fallback.
class AiParseService {
  const AiParseService({this._localAi, this._gateway});

  final LocalAiService? _localAi;
  final AiGatewayClient? _gateway;

  bool get requiresSharing => _gateway != null;
  void checkApproved(AiInput input, AiTextGrant sharing) => _gateway!
      .checkGrant(sharing, AiTextTask.journalExtract, input.gatewayText);

  Future<AiParseResult> parseApproved(
    AiInput input,
    AiTextGrant sharing,
  ) async {
    final remote = _gateway;
    if (remote == null) throw const AiGatewayException('disabled');
    final result = await remote.execute(
      sharing,
      AiTextTask.journalExtract,
      input.gatewayText,
    );
    if (result is! Map<String, dynamic>) {
      throw const AiGatewayException('unavailable');
    }
    return AiParseResult.fromJson(result);
  }

  Future<AiParseResult> parse(AiInput input) async {
    if (_gateway != null) throw const AiGatewayException('consent_required');
    // Legacy injected local services remain testable, but production no longer
    // installs a local model. No direct provider HTTP fallback exists.
    final local = _localAi;
    if (local != null && await local.isAvailable()) {
      return _parseOnDevice(local, input);
    }
    throw const AiParseException.cloudDisabled();
  }

  /// Low-confidence, no-action result. Because [AiParseResult.needsConfirmation]
  /// is true when confidence < 0.6, a malformed/empty Gemini response routes to
  /// the manual confirmation path rather than throwing.
  static const _emptyResult = AiParseResult(confidence: 0.0, actions: []);

  /// Cihaz-içi çıkarım şeması — bulut yolunun _systemPrompt şemasının düz
  /// (flat) karşılığı. `AiAction.fromJson` alanları data haritasından
  /// okuduğu için eylem alanları tek seviyede toplanır.
  static const _onDeviceSchema = <String, Object?>{
    'type': 'object',
    'properties': {
      'confidence': {'type': 'number'},
      'actions': {
        'type': 'array',
        'items': {
          'type': 'object',
          'properties': {
            'type': {
              'type': 'string',
              'enum': [
                'health_log',
                'education_log',
                'finance_tx',
                'life_alignment',
                'unknown',
              ],
            },
            'date': {'type': 'string'},
            'calories': {'type': 'integer'},
            'protein_g': {'type': 'integer'},
            'carbs_g': {'type': 'integer'},
            'fats_g': {'type': 'integer'},
            'water_ml': {'type': 'integer'},
            'sleep_hours': {'type': 'number'},
            'cardio_minutes': {'type': 'integer'},
            'workout_completed': {'type': 'boolean'},
            'stretch_completed': {'type': 'boolean'},
            'course_name': {'type': 'string'},
            'minutes_studied': {'type': 'integer'},
            'completed': {'type': 'boolean'},
            'tx_type': {
              'type': 'string',
              'enum': ['income', 'expense', 'saving', 'invest', 'withdraw'],
            },
            'amount': {'type': 'number'},
            'category': {'type': 'string'},
            'note': {'type': 'string'},
            'alignment_score': {'type': 'integer'},
            'reason': {'type': 'string'},
          },
          'required': ['type'],
        },
      },
    },
    'required': ['confidence', 'actions'],
  };

  /// Cihaz-içi Gemma ile şema-bağlı çıkarım. Başarısız/şema-dışı çıktı →
  /// düşük güvenli boş sonuç: akış manuel onaya düşer, UYDURMA VERİ ÜRETİLMEZ.
  Future<AiParseResult> _parseOnDevice(LocalAiService ai, AiInput input) async {
    final todayStr = DateTime.now().toIso8601String().split('T')[0];
    try {
      final out = await ai.extractStructured(
        'Extract trackable data from this journal entry as actions. '
        'Today is $todayStr; use it when the entry says today. '
        'Use type "unknown" with a reason when unsure. '
        'Omit any field you are not sure about — never invent values. '
        'Entry: "${input.rawText}"',
        _onDeviceSchema,
      );
      return AiParseResult.fromJson(Map<String, dynamic>.from(out));
    } catch (_) {
      return _emptyResult;
    }
  }
}

class AiParseException implements Exception {
  final String message;
  AiParseException(this.message);

  /// Bulut AI derleme zamanında kapalı (store build'lerinin normal hâli).
  /// Ekran bunu "hata" gibi değil, "bu özellik bu sürümde cihaz-içi AI ile
  /// çalışır" biçiminde sunmalı — mesaj l10n'dan gelir, burada anahtar taşınır.
  const AiParseException.cloudDisabled() : message = 'cloudDisabled';

  bool get isCloudDisabled => message == 'cloudDisabled';

  @override
  String toString() => 'AiParseException: $message';
}
