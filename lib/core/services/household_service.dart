import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/config/supabase_config.dart';
import 'package:lifeos/domain/household/household_models.dart';
import 'package:lifeos/domain/household/invite_code_generator.dart';

/// Thin facade over Supabase for the couples / shared-household feature.
///
/// All authorisation is enforced server-side by RLS policies in
/// `supabase/migrations/20260512_households.sql`. The service therefore
/// trusts whatever Supabase returns: if a row is visible, the user is
/// allowed to read it.
class HouseholdService {
  HouseholdService(this._client, {InviteCodeGenerator? codes})
      : _codes = codes ?? InviteCodeGenerator();

  final SupabaseClient _client;
  final InviteCodeGenerator _codes;

  String? get _userId => _client.auth.currentUser?.id;

  /// Oturum açmış kullanıcının id'si — ekran "hangi kart benim" ayrımını
  /// buna göre yapar (yalnız kendi paylaşım satırım düzenlenebilir).
  String? get currentUserId => _userId;

  /// Lists every household the current user belongs to (via membership or
  /// ownership).
  Future<List<Household>> myHouseholds() async {
    final userId = _userId;
    if (userId == null) return const [];
    // RLS filters automatically; we just SELECT *.
    final rows = await _client
        .from('households')
        .select('*')
        .filter('deleted_at', 'is', null)
        .order('created_at', ascending: false);
    return (rows as List)
        .map((row) => Household.fromRow(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  Future<Household> create({String name = 'Home'}) async {
    final userId = _userId;
    if (userId == null) {
      throw StateError('Cannot create a household without an authenticated user.');
    }
    final inserted = await _client
        .from('households')
        .insert({'owner_id': userId, 'name': name})
        .select()
        .single();
    final household = Household.fromRow(Map<String, dynamic>.from(inserted));
    // v2 L-026 / karar K-A — sahip de üye olarak kaydedilir ama HİÇBİR
    // paylaşım açık DOĞMAZ. Eskiden finans/takvim/yaşam `true` başlıyordu:
    // "paylaşım açık doğdu" davranışı gizlilik beyanlarımızla çelişiyordu.
    // Kullanıcı neyi paylaşacağına kendisi karar verir.
    await _client.from('household_members').insert({
      'household_id': household.id,
      'user_id': userId,
      'role': HouseholdRole.owner.id,
      'share_finance': false,
      'share_calendar': false,
      'share_life': false,
      'share_health': false,
    });
    return household;
  }

  Future<List<HouseholdMember>> members(String householdId) async {
    final rows = await _client
        .from('household_members')
        .select('*')
        .eq('household_id', householdId)
        .filter('deleted_at', 'is', null)
        .order('joined_at');
    return (rows as List)
        .map((row) =>
            HouseholdMember.fromRow(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  Future<HouseholdMember> updateMyShares(
    HouseholdMember updated,
  ) async {
    final row = await _client
        .from('household_members')
        .update(updated.toShareUpdate())
        .eq('id', updated.id)
        .select()
        .single();
    return HouseholdMember.fromRow(Map<String, dynamic>.from(row));
  }

  /// Creates an invitation row that the user can text out-of-band. Returns
  /// the generated code (e.g. "7K2-9XR").
  Future<HouseholdInvitation> createInvite(
    String householdId, {
    HouseholdRole intendedRole = HouseholdRole.partner,
  }) async {
    final userId = _userId;
    if (userId == null) {
      throw StateError('Cannot invite without an authenticated user.');
    }
    final code = _codes.next();
    final row = await _client
        .from('household_invitations')
        .insert({
          'household_id': householdId,
          'code': code,
          'invited_by': userId,
          'intended_role': intendedRole.id,
        })
        .select()
        .single();
    return HouseholdInvitation.fromRow(Map<String, dynamic>.from(row));
  }

  /// Consumes an invitation code, joining the calling user to the host's
  /// household with the role recorded on the invitation. Returns the new
  /// member id, or throws on invalid / expired / consumed codes.
  Future<String> joinByCode(String code) async {
    final rpc = await _client.rpc(
      'consume_household_invitation',
      params: {'invite_code': code},
    );
    if (rpc is String) return rpc;
    if (rpc is Map && rpc.containsKey('id')) return rpc['id'] as String;
    throw StateError('Unexpected RPC return: $rpc');
  }
}

/// Riverpod surface. Callers `ref.read` this to interact with households.
///
/// Returns `null` when Supabase isn't initialised (local-first / offline
/// mode). Household sharing is a Plus+ feature and Supabase isn't
/// required for the rest of the app to run.
final householdServiceProvider = Provider<HouseholdService?>((ref) {
  if (!SupabaseConfig.isConfigured) return null;
  try {
    final client = Supabase.instance.client;
    return HouseholdService(client);
  } catch (_) {
    // Supabase.initialize hasn't been called yet (e.g. local-only build).
    return null;
  }
});

/// Stream-like future provider that surfaces every household the current
/// user belongs to. Returns an empty list when Supabase isn't configured.
final myHouseholdsProvider = FutureProvider<List<Household>>((ref) {
  final service = ref.read(householdServiceProvider);
  if (service == null) return Future.value(const []);
  return service.myHouseholds();
});
