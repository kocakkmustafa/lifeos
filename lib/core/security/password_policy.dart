/// Reusable password policy for enforcing strong passwords.
///
/// Rules:
/// - Minimum 8 characters
/// - At least 1 uppercase letter
/// - At least 1 lowercase letter
/// - At least 1 digit
/// - At least 1 special character
class PasswordPolicy {
  PasswordPolicy._();

  static const int minLength = 8;

  static const List<PasswordRule> _rules = [
    PasswordRule(
      id: 'min_length',
      description: 'At least $minLength characters',
      pattern: null,
    ),
    PasswordRule(
      id: 'uppercase',
      description: 'At least 1 uppercase letter',
      pattern: r'[A-Z]',
    ),
    PasswordRule(
      id: 'lowercase',
      description: 'At least 1 lowercase letter',
      pattern: r'[a-z]',
    ),
    PasswordRule(
      id: 'digit',
      description: 'At least 1 digit',
      pattern: r'[0-9]',
    ),
    PasswordRule(
      id: 'special',
      description: 'At least 1 special character (!@#\$%^&*...)',
      pattern: r'''[!@#$%^&*()_+\-=\[\]{};':"\\|,.<>\/?`~]''',
    ),
  ];

  /// Returns a list of all defined rules.
  static List<PasswordRule> get rules => List.unmodifiable(_rules);

  /// Validates [password] and returns a list of failed [PasswordRule]s.
  /// An empty list means the password meets all requirements.
  static List<PasswordRule> validate(String password) {
    final failures = <PasswordRule>[];
    for (final rule in _rules) {
      if (rule.id == 'min_length') {
        if (password.length < minLength) {
          failures.add(rule);
        }
      } else if (rule.pattern != null) {
        if (!RegExp(rule.pattern!).hasMatch(password)) {
          failures.add(rule);
        }
      }
    }
    return failures;
  }

  /// Returns `true` when [password] satisfies every rule.
  static bool isValid(String password) => validate(password).isEmpty;

  /// Returns a [PasswordStrength] rating for [password].
  static PasswordStrength strength(String password) {
    if (password.isEmpty) return PasswordStrength.none;
    final failures = validate(password);
    final passed = _rules.length - failures.length;
    if (passed <= 2) return PasswordStrength.weak;
    if (passed <= 4) return PasswordStrength.medium;
    return PasswordStrength.strong;
  }
}

/// A single password validation rule.
class PasswordRule {
  const PasswordRule({
    required this.id,
    required this.description,
    required this.pattern,
  });

  final String id;
  final String description;

  /// Regex pattern to test against. `null` for rules checked via custom logic
  /// (e.g. minimum length).
  final String? pattern;
}

/// Strength rating derived from how many rules a password satisfies.
enum PasswordStrength {
  none,
  weak,
  medium,
  strong;

  String get label {
    switch (this) {
      case PasswordStrength.none:
        return '';
      case PasswordStrength.weak:
        return 'Weak';
      case PasswordStrength.medium:
        return 'Medium';
      case PasswordStrength.strong:
        return 'Strong';
    }
  }
}
