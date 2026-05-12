import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/household/household_models.dart';

void main() {
  group('HouseholdRoleCodec', () {
    test('encodes and decodes known roles', () {
      expect(HouseholdRole.owner.id, 'owner');
      expect(HouseholdRole.partner.id, 'partner');
      expect(HouseholdRole.guest.id, 'guest');
      expect(HouseholdRoleCodec.fromId('owner'), HouseholdRole.owner);
      expect(HouseholdRoleCodec.fromId('partner'), HouseholdRole.partner);
      expect(HouseholdRoleCodec.fromId('guest'), HouseholdRole.guest);
    });

    test('defaults unknown roles to partner', () {
      expect(HouseholdRoleCodec.fromId(null), HouseholdRole.partner);
      expect(HouseholdRoleCodec.fromId('admin'), HouseholdRole.partner);
    });
  });

  group('Household.fromRow', () {
    test('parses a typical Supabase response', () {
      final h = Household.fromRow({
        'id': 'h1',
        'owner_id': 'u1',
        'name': 'Our Home',
        'created_at': '2026-05-12T00:00:00Z',
        'updated_at': '2026-05-12T01:00:00Z',
        'deleted_at': null,
      });
      expect(h.id, 'h1');
      expect(h.ownerId, 'u1');
      expect(h.name, 'Our Home');
      expect(h.deletedAt, isNull);
      expect(h.createdAt.toIso8601String().startsWith('2026-05-12'), isTrue);
    });

    test('defaults the name when missing', () {
      final h = Household.fromRow({
        'id': 'h2',
        'owner_id': 'u1',
        'name': null,
        'created_at': '2026-05-12T00:00:00Z',
        'updated_at': '2026-05-12T00:00:00Z',
      });
      expect(h.name, 'Home');
    });
  });

  group('HouseholdMember', () {
    test('share flags default to private', () {
      final m = HouseholdMember.fromRow({
        'id': 'm1',
        'household_id': 'h1',
        'user_id': 'u1',
        'role': 'partner',
        'joined_at': '2026-05-12T00:00:00Z',
        'updated_at': '2026-05-12T00:00:00Z',
      });
      expect(m.shareFinance, isFalse);
      expect(m.shareCalendar, isFalse);
      expect(m.shareLife, isFalse);
      expect(m.shareHealth, isFalse);
    });

    test('copyWith preserves immutable fields', () {
      final m = HouseholdMember.fromRow({
        'id': 'm2',
        'household_id': 'h1',
        'user_id': 'u1',
        'role': 'partner',
        'joined_at': '2026-05-12T00:00:00Z',
        'updated_at': '2026-05-12T00:00:00Z',
      });
      final updated = m.copyWith(shareFinance: true, shareLife: true);
      expect(updated.id, 'm2');
      expect(updated.userId, 'u1');
      expect(updated.householdId, 'h1');
      expect(updated.shareFinance, isTrue);
      expect(updated.shareLife, isTrue);
      expect(updated.shareCalendar, isFalse);
      expect(updated.shareHealth, isFalse);
    });

    test('toShareUpdate emits only the four share columns', () {
      final m = HouseholdMember(
        id: 'm3',
        householdId: 'h1',
        userId: 'u1',
        role: HouseholdRole.partner,
        joinedAt: DateTime.parse('2026-05-12T00:00:00Z'),
        updatedAt: DateTime.parse('2026-05-12T00:00:00Z'),
        shareFinance: true,
      );
      final update = m.toShareUpdate();
      expect(update.keys.toSet(), {
        'share_finance',
        'share_calendar',
        'share_life',
        'share_health',
      });
      expect(update['share_finance'], isTrue);
      expect(update['share_calendar'], isFalse);
    });
  });

  group('HouseholdInvitation.isActive', () {
    test('returns true when not consumed and not expired', () {
      final i = HouseholdInvitation(
        id: 'i1',
        householdId: 'h1',
        code: 'ABC-1234',
        invitedBy: 'u1',
        intendedRole: HouseholdRole.partner,
        expiresAt: DateTime.now().add(const Duration(hours: 24)),
        createdAt: DateTime.now(),
      );
      expect(i.isActive, isTrue);
    });

    test('returns false once consumed', () {
      final i = HouseholdInvitation(
        id: 'i2',
        householdId: 'h1',
        code: 'ABC-1234',
        invitedBy: 'u1',
        intendedRole: HouseholdRole.partner,
        expiresAt: DateTime.now().add(const Duration(hours: 24)),
        consumedAt: DateTime.now(),
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      );
      expect(i.isActive, isFalse);
    });

    test('returns false once expired', () {
      final i = HouseholdInvitation(
        id: 'i3',
        householdId: 'h1',
        code: 'ABC-1234',
        invitedBy: 'u1',
        intendedRole: HouseholdRole.partner,
        expiresAt: DateTime.now().subtract(const Duration(hours: 1)),
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      );
      expect(i.isActive, isFalse);
    });
  });
}
