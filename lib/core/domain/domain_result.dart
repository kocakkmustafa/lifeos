import 'package:lifeos/core/entitlement/feature.dart';

abstract class DomainResult<T> {}

class Success<T> extends DomainResult<T> {
  final T data;
  Success(this.data);
}

class Failure<T> extends DomainResult<T> {
  final String message;
  Failure(this.message);
}

class LimitedAccessResult<T> extends DomainResult<T> {
  final Feature requiredFeature;
  LimitedAccessResult(this.requiredFeature);
}
