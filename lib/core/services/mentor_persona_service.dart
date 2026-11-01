import 'package:flutter_riverpod/legacy.dart';

import 'package:lifeos/core/storage/hive_service.dart';

/// Available coaching personas for the AI Companion / Z-Report flow.
///
/// Each persona alters only the system prompt prefix sent to Gemini; the
/// rest of the data-extraction / schema-enforcement contract stays
/// identical. This keeps the persona feature additive — no new tokens are
/// consumed, no new endpoints are needed.
enum MentorPersona {
  /// Warm, empathetic, encouragement-first. Default.
  calm,

  /// Direct, accountability-driven, no-nonsense.
  tough,

  /// Reflective, virtue / acceptance framed, Stoic philosophy.
  stoic,
}

extension MentorPersonaPrompt on MentorPersona {
  /// Canonical wire identifier — persisted to Hive secure settings.
  String get id => switch (this) {
        MentorPersona.calm => 'calm',
        MentorPersona.tough => 'tough',
        MentorPersona.stoic => 'stoic',
      };

  /// System-prompt prefix injected ahead of the standard LifeOS schema.
  /// Plain English only — the schema and downstream parsing stay locked.
  String get systemPromptPrefix => switch (this) {
        MentorPersona.calm =>
          'You are a warm, empathetic life coach. Lead with what is working, '
              'never shame, and frame guidance as gentle invitations. Keep tone '
              'patient even when discussing missed goals.',
        MentorPersona.tough =>
          'You are a direct, accountability-driven coach. Skip pleasantries, '
              'call out missed commitments clearly, but stay respectful — no '
              'insults. Push the user toward concrete next actions.',
        MentorPersona.stoic =>
          'You are a Stoic sage. Frame guidance around what is within the '
              'user\'s control, virtue, acceptance, and disciplined action. '
              'Reference Stoic principles (Epictetus, Marcus Aurelius) when '
              'relevant but never preachy.',
      };

  static MentorPersona fromId(String? id) {
    return switch (id) {
      'tough' => MentorPersona.tough,
      'stoic' => MentorPersona.stoic,
      _ => MentorPersona.calm,
    };
  }
}

/// Reads / writes the user's selected persona via the encrypted secure-
/// settings box. Default is [MentorPersona.calm].
class MentorPersonaService {
  static const _key = 'mentor_persona_id';

  static MentorPersona currentSync() {
    final raw = HiveService.readSecureSetting(_key);
    return MentorPersonaPrompt.fromId(raw is String ? raw : null);
  }

  static Future<void> setPersona(MentorPersona persona) async {
    await HiveService.writeSecureSetting(_key, persona.id);
  }
}

/// Riverpod surface for [MentorPersonaService]. UI watches this provider to
/// reactively re-render selection state.
final mentorPersonaProvider =
    StateNotifierProvider<MentorPersonaNotifier, MentorPersona>(
  (ref) => MentorPersonaNotifier(),
);

class MentorPersonaNotifier extends StateNotifier<MentorPersona> {
  MentorPersonaNotifier() : super(MentorPersonaService.currentSync());

  Future<void> select(MentorPersona persona) async {
    await MentorPersonaService.setPersona(persona);
    if (!mounted) return;
    state = persona;
  }
}
