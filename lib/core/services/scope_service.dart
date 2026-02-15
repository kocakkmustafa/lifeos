class ScopeService {
  ScopeService._();

  static const String guestScope = 'guest';
  static String? _userId;

  static void setCurrentUserId(String? userId) {
    _userId = userId;
  }

  static String? currentUserId() => _userId;

  static String currentScope() {
    return _userId ?? guestScope;
  }
}
