import 'dart:math';

/// Generates short, human-readable invitation codes for household sharing.
///
/// Format: `XXX-XXXX` where each character is from a 31-character alphabet
/// that intentionally drops visually ambiguous symbols ("0", "O", "I", "1",
/// "L"). At 31^7 ≈ 27 billion possible codes the collision probability
/// across a single household's lifetime is negligible — but Supabase's
/// `UNIQUE` constraint on `code` catches the pathological case for us.
class InviteCodeGenerator {
  /// 31 characters — no 0, O, I, 1, L (look-alike pairs).
  static const _alphabet = '23456789ABCDEFGHJKMNPQRSTUVWXYZ';

  final Random _random;

  InviteCodeGenerator({Random? random}) : _random = random ?? Random.secure();

  String next() {
    String pick(int n) {
      return List<String>.generate(
        n,
        (_) => _alphabet[_random.nextInt(_alphabet.length)],
      ).join();
    }

    return '${pick(3)}-${pick(4)}';
  }
}
