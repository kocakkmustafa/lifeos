import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/services/ai_gateway.dart';

/// [ConsentRemote] üzerinden `ai-gateway` `PUT` / `DELETE` (LIFE-155).
/// Rıza metni sürümü istemcinin tek kaynağıdır
/// ([AiGatewayClient.consentVersion]); başka sürüm gönderilmez.
class AiGatewayConsentRemote implements ConsentRemote {
  const AiGatewayConsentRemote(this.client);
  final AiGatewayClient client;

  @override
  Future<void> put({
    required String consentVersion,
    required List<String> scope,
    required String account,
  }) {
    if (consentVersion != AiGatewayClient.consentVersion) {
      return Future.error(const ConsentRemoteFailure('version_mismatch'));
    }
    return _call(() => client.putConsent(scope, account: account));
  }

  @override
  Future<void> delete({required String account}) =>
      _call(() => client.deleteConsent(account: account));

  /// Bağlantı hatasında ([AiGatewayException.cause] dolu; sunucunun reddi
  /// değil) istek sunucuya ulaşmış olabilir ve sonradan işlenebilir.
  static Future<void> _call(Future<void> Function() request) async {
    try {
      await request();
    } on AiGatewayException catch (e) {
      if (e.cause == null) rethrow;
      throw const ConsentRemoteOutcomeUnknown();
    }
  }
}
