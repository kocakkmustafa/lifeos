import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';

/// Explicit text-sharing gateway only. The phone runs no AI model (LIFE-093) and
/// there is no direct provider HTTP fallback.
class AiParseService {
  const AiParseService({this._gateway});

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
    throw const AiParseException.cloudDisabled();
  }
}

class AiParseException implements Exception {
  final String message;
  AiParseException(this.message);

  /// Bulut AI derleme zamanında kapalı (store build'lerinin normal hâli).
  /// Ekran bunu "hata" gibi değil, "bu özellik şu an kapalı" biçiminde sunmalı
  /// — mesaj l10n'dan gelir, burada anahtar taşınır.
  const AiParseException.cloudDisabled() : message = 'cloudDisabled';

  bool get isCloudDisabled => message == 'cloudDisabled';

  @override
  String toString() => 'AiParseException: $message';
}
