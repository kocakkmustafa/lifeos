import 'package:flutter_riverpod/legacy.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/own_marks.dart';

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

  /// An erase waits until a choice that has begun is written whole, then
  /// takes it like any other. While one runs, no choice begins
  /// ([BackupOperationCancelled]).
  static Future<void> setPersona(MentorPersona persona) async {
    final running = BackupLifecycle.begin();
    try {
      await _choose(persona);
    } finally {
      running.close();
    }
  }

  static Future<void> _choose(MentorPersona persona) async {
    final scope = ScopeService.currentScope();
    final mark = OwnMarks.digest(_key, persona.id);
    // The same manner once more: one's own choice too when somebody else is
    // known to have made it; of nobody known, it stays nobody's.
    final before = HiveService.readSecureSetting(_key);
    if (before != persona.id || OwnMarks.othersHave(scope, _key, mark)) {
      final was = OwnMarks.digest(_key, '$before');
      final own = OwnMarks.names(OwnMarks.of(scope)[_key], was);
      await OwnMarks.note(scope, {
        _key: own ? OwnMarks.changed(was, mark) : mark,
      });
    }
    await HiveService.writeSecureSetting(_key, persona.id);
  }

  /// L2-225: takes back the choice of [scope] when it is the one in force and
  /// nobody else made it too. For an erase while others stay on this phone.
  static Future<void> forget(String scope) async {
    final mark = (await OwnMarks.forErase(scope))[_key];
    final now = HiveService.readSecureSetting(_key);
    if (now is! String || !OwnMarks.onlyOwn(scope, _key, now, mark)) return;
    await HiveService.deleteSecureSetting(_key);
    if (HiveService.readSecureSetting(_key) != null) {
      throw StateError('Private settings erasure readback failed');
    }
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

  /// Choices that were not taken because an erase ran. A screen compares it
  /// across a [select] and says so.
  int get notTaken => _notTaken;
  int _notTaken = 0;

  Future<void> select(MentorPersona persona) async {
    try {
      await MentorPersonaService.setPersona(persona);
    } on BackupOperationCancelled {
      _notTaken++; // an erase runs: the choice was not made
      return;
    }
    if (!mounted) return;
    state = persona;
  }
}
