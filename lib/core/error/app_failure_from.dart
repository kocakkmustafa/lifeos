import 'dart:io' show SocketException;

import 'package:http/http.dart' as http;
import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/core/services/ai_gateway_failure.dart';

/// LIFE-177 dilim 3: turns whatever a `catch` caught into an [AppFailure] so the
/// UI shows the single mapper text. The raw object stays in `cause` and is only
/// shown in a collapsed "details" field. Never throws.
AppFailure appFailureFrom(Object error, [StackTrace? stackTrace]) {
  if (error is AppFailure) return error;
  if (error is AiGatewayException) {
    final mapped = error.toAppFailure();
    if (mapped != null) return mapped;
  }
  if (error is SocketException || error is http.ClientException) {
    return NetworkUnavailableFailure(cause: error, stackTrace: stackTrace);
  }
  return UnknownFailure(cause: error, stackTrace: stackTrace);
}
