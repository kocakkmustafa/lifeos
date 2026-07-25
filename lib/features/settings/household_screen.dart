import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/household_service.dart';
import 'package:lifeos/domain/household/household_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/settings/household` — Claude Design V2.
///
/// 1:1 port of `Household.html`: serif hero "Hane: Ev.", member cards
/// (owner: ink-primary 1.5px border, accent-soft "K" initials avatar),
/// share flag rows (mono caps domain + italic level + circular dark
/// switch), dashed invite card that promotes to accent-soft active state
/// with mono code + 72h timer + Kopyala/Paylaş actions.
class HouseholdScreen extends ConsumerWidget {
  const HouseholdScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(myHouseholdsProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: LifeTokens.bgPrimary,
      body: SafeArea(
        child: async.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: LifeTokens.accent),
          ),
          error: (e, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                '${l10n.error}: $e',
                style: LifeType.aiVoice(context),
              ),
            ),
          ),
          data: (households) {
            // If no households, show empty state with create CTA
            if (households.isEmpty) {
              return _EmptyHousehold(
                onCreate: () => _createHousehold(context, ref),
                onJoin: () => _joinByCode(context, ref),
              );
            }
            return _HouseholdDetailView(household: households.first);
          },
        ),
      ),
    );
  }

  Future<void> _createHousehold(BuildContext context, WidgetRef ref) async {
    final service = ref.read(householdServiceProvider);
    if (service == null) {
      _showSupabaseOffline(context);
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final name = await _askText(context,
        title: l10n.settingsHouseholdCreateDialogTitle,
        hint: l10n.settingsHouseholdCreateDialogHint);
    if (name == null) return;
    try {
      await service.create(name: name);
      ref.invalidate(myHouseholdsProvider);
    } catch (e) {
      debugPrint('household create failed: $e');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.genericError)));
    }
  }

  Future<void> _joinByCode(BuildContext context, WidgetRef ref) async {
    final service = ref.read(householdServiceProvider);
    if (service == null) {
      _showSupabaseOffline(context);
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final code = await _askText(context,
        title: l10n.settingsHouseholdJoinDialogTitle, hint: 'XXX-XXXX');
    if (code == null) return;
    try {
      await service.joinByCode(code.toUpperCase());
      ref.invalidate(myHouseholdsProvider);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsHouseholdJoinedSnack)),
      );
    } catch (e) {
      debugPrint('household join failed: $e');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.genericError)));
    }
  }

  void _showSupabaseOffline(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.settingsHouseholdOfflineSnack,
        ),
      ),
    );
  }

  Future<String?> _askText(
    BuildContext context, {
    required String title,
    String? hint,
  }) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final l10n = AppLocalizations.of(ctx)!;
        return AlertDialog(
          backgroundColor: LifeTokens.bgPrimary,
          title: Text(title, style: LifeType.h2(ctx)),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: LifeTokens.bgInset,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
            onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.settingsDialogDismissButton),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              style: FilledButton.styleFrom(backgroundColor: LifeTokens.accent),
              child: Text(l10n.settingsDialogConfirmButton),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (result == null || result.isEmpty) return null;
    return result;
  }
}

class _EmptyHousehold extends StatelessWidget {
  final VoidCallback onCreate;
  final VoidCallback onJoin;
  const _EmptyHousehold({required this.onCreate, required this.onJoin});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
      children: [
        Row(
          children: [
            TextButton.icon(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.chevron_left,
                  size: 18, color: LifeTokens.inkSecondary),
              label: Text(l10n.settingsHouseholdBackToSettings,
                  style: LifeType.body(context).copyWith(
                    fontSize: 14,
                    color: LifeTokens.inkSecondary,
                  )),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(l10n.settingsHouseholdEmptyHero,
            style: LifeType.h1(context).copyWith(fontSize: 24)),
        const SizedBox(height: 8),
        Text(l10n.settingsHouseholdEmptyLabel,
            style: LifeType.sectionLabel(context)),
        const SizedBox(height: 26),
        Container(
          padding: const EdgeInsets.only(left: 14),
          decoration: const BoxDecoration(
            border: Border(
              left: BorderSide(color: LifeTokens.line, width: 2),
            ),
          ),
          child: Text(
            l10n.settingsHouseholdEmptyQuote,
            style: LifeType.aiVoice(context).copyWith(fontSize: 16),
          ),
        ),
        const SizedBox(height: 26),
        FilledButton(
          onPressed: onCreate,
          style: FilledButton.styleFrom(
            backgroundColor: LifeTokens.accent,
            minimumSize: const Size.fromHeight(48),
            shape: const StadiumBorder(),
          ),
          child: Text(l10n.settingsHouseholdCreateButton),
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: onJoin,
          style: OutlinedButton.styleFrom(
            foregroundColor: LifeTokens.inkPrimary,
            side: const BorderSide(color: LifeTokens.line),
            minimumSize: const Size.fromHeight(48),
            shape: const StadiumBorder(),
          ),
          child: Text(l10n.settingsHouseholdJoinButton),
        ),
      ],
    );
  }
}

class _HouseholdDetailView extends ConsumerStatefulWidget {
  final Household household;
  const _HouseholdDetailView({required this.household});

  @override
  ConsumerState<_HouseholdDetailView> createState() =>
      _HouseholdDetailViewState();
}

class _HouseholdDetailViewState extends ConsumerState<_HouseholdDetailView> {
  List<HouseholdMember>? _members;
  bool _loading = true;
  String? _error;
  String? _inviteCode;
  bool _generatingInvite = false;

  String? get _myUserId => ref.read(householdServiceProvider)?.currentUserId;


  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final service = ref.read(householdServiceProvider);
    if (service == null) {
      setState(() {
        _members = const [];
        _loading = false;
      });
      return;
    }
    try {
      final members = await service.members(widget.household.id);
      if (!mounted) return;
      setState(() {
        _members = members;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  /// Kendi paylaşım tercihimi KALICI yazar (`household_members` RLS'i yalnız
  /// kendi satırıma izin verir). Yazım başarısızsa hata yukarı fırlatılır;
  /// `_ShareRow` anahtarı geri alır.
  Future<void> _updateMyShares(HouseholdMember updated) async {
    final service = ref.read(householdServiceProvider);
    if (service == null) throw StateError('household service unavailable');
    final saved = await service.updateMyShares(updated);
    if (!mounted) return;
    setState(() {
      final list = [...?_members];
      final i = list.indexWhere((m) => m.id == saved.id);
      if (i >= 0) list[i] = saved;
      _members = list;
    });
  }

  Future<void> _generateInvite() async {
    final service = ref.read(householdServiceProvider);
    if (service == null) return;
    setState(() => _generatingInvite = true);
    try {
      final invite = await service.createInvite(widget.household.id);
      if (!mounted) return;
      setState(() => _inviteCode = invite.code);
    } catch (e) {
      debugPrint('household invite generation failed: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.genericError)),
      );
    } finally {
      if (mounted) setState(() => _generatingInvite = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
      children: [
        Row(
          children: [
            TextButton.icon(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.chevron_left,
                  size: 18, color: LifeTokens.inkSecondary),
              label: Text(l10n.settingsHouseholdBackToSettings,
                  style: LifeType.body(context).copyWith(
                    fontSize: 14,
                    color: LifeTokens.inkSecondary,
                  )),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            const Spacer(),
            const Text('⋯',
                style: TextStyle(
                    fontSize: 18, color: LifeTokens.inkSecondary)),
          ],
        ),
        const SizedBox(height: 18),
        Text(l10n.settingsHouseholdDetailHero(widget.household.name),
            style: LifeType.h1(context).copyWith(fontSize: 24)),
        const SizedBox(height: 8),
        Text(
          l10n.settingsHouseholdMembersShares((_members ?? const []).length),
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: 22),
        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(
                child: CircularProgressIndicator(color: LifeTokens.accent)),
          )
        else if (_error != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(_error!,
                style: LifeType.aiVoice(context)
                    .copyWith(color: LifeTokens.danger)),
          )
        else ...[
          for (final m in (_members ?? const <HouseholdMember>[]))
            _MemberCard(
              member: m,
              isMe: m.userId == _myUserId,
              onShareChanged: m.userId == _myUserId ? _updateMyShares : null,
            ),
          if ((_members ?? const []).isEmpty)
            const _OwnerStubCard(),
        ],
        const SizedBox(height: 14),
        _InviteCard(
          code: _inviteCode,
          loading: _generatingInvite,
          onGenerate: _generateInvite,
        ),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.only(top: 18),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: LifeTokens.line)),
          ),
          child: Text(
            // v2 L-026/L-041 — üç kademeli DÜRÜST metin:
            //  * sunucu hiç cevap vermiyorsa (hane tabloları üretimde YOK —
            //    2026-07-25'te kanıtlandı) hiçbir vaat kurulmaz;
            //  * tablolar varsa ama paylaşım kapısı canlı değilse "tercihin
            //    kaydedilir, veri paylaşılmaz";
            //  * paylaşım canlıysa gerçek-zamanlı metin.
            _error != null
                ? l10n.settingsHouseholdUnavailable
                : kHouseholdSharingLive
                    ? l10n.settingsHouseholdFooter
                    : l10n.settingsHouseholdFooterPreview,
            style: LifeType.caption(context).copyWith(fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _OwnerStubCard extends StatelessWidget {
  const _OwnerStubCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 19.5, vertical: 21.5),
      decoration: BoxDecoration(
        color: LifeTokens.bgPrimary,
        border: Border.all(color: LifeTokens.inkPrimary, width: 1.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _Avatar(initial: 'K', bg: LifeTokens.accentSoft, fg: LifeTokens.accent),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.settingsHouseholdSelf,
                        style: LifeType.h2(context).copyWith(fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(l10n.settingsHouseholdRoleOwnerQuoted,
                        style: LifeType.aiVoice(context).copyWith(
                          fontSize: 13,
                          color: LifeTokens.inkTertiary,
                        )),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          for (final domain in _ownerShareDomains)
            _ShareRow(
              domain: domain,
              level: l10n.settingsHouseholdShareLevelFull,
              on: true,
            ),
        ],
      ),
    );
  }

  static const _ownerShareDomains = [
    LifeDomain.finance,
    LifeDomain.life,
    LifeDomain.health,
    LifeDomain.vehicle,
  ];
}

/// v2 L-026 — üye kartı. Paylaşım satırları artık **gerçek** üye
/// bayraklarını gösterir ve yalnız KULLANICININ KENDİ satırı düzenlenebilir
/// (Supabase RLS `household_members_self_update` de bunu zorunlu kılar).
/// Hane paylaşımının SUNUCU tarafı canlı mı?
///
/// v2 L-026 — paylaşım bayrakları bugün kaydediliyor ama hiçbir RLS
/// politikası onları okumuyor ve üye-arası veri okuma yolu yok. Bu bayrak,
/// gerçek paylaşım (RPC + politikalar) üretime uygulanınca `true` yapılır;
/// alt bilgi metni de o an "gerçek zamanlı paylaşım" diline geçer.
/// Tasarım + kapı kararları: `workspace/L-026-HANE-PAYLASIMI-TASARIM.md`.
const bool kHouseholdSharingLive = false;

class _MemberCard extends StatelessWidget {
  final HouseholdMember member;

  /// Bu kart oturum açmış kullanıcının kendi üyeliği mi?
  final bool isMe;

  /// Kendi satırında bir alanı açıp kapatınca çağrılır.
  final Future<void> Function(HouseholdMember updated)? onShareChanged;

  const _MemberCard({
    required this.member,
    this.isMe = false,
    this.onShareChanged,
  });

  bool get _isOwner => member.role == HouseholdRole.owner;

  bool _flagFor(LifeDomain d) => switch (d) {
        LifeDomain.finance => member.shareFinance,
        LifeDomain.education => member.shareCalendar,
        LifeDomain.life => member.shareLife,
        LifeDomain.health => member.shareHealth,
        _ => false,
      };

  HouseholdMember _withFlag(LifeDomain d, bool v) => switch (d) {
        LifeDomain.finance => member.copyWith(shareFinance: v),
        LifeDomain.education => member.copyWith(shareCalendar: v),
        LifeDomain.life => member.copyWith(shareLife: v),
        LifeDomain.health => member.copyWith(shareHealth: v),
        _ => member,
      };

  String get _initial {
    final n = member.userId.trim();
    return n.isNotEmpty ? n[0].toUpperCase() : '?';
  }

  String _roleLabel(AppLocalizations l10n) {
    switch (member.role) {
      case HouseholdRole.owner:
        return l10n.settingsHouseholdRoleOwner;
      case HouseholdRole.partner:
        return l10n.settingsHouseholdRolePartner;
      case HouseholdRole.guest:
        return l10n.settingsHouseholdRoleGuest;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: EdgeInsets.symmetric(
        horizontal: _isOwner ? 19.5 : 20,
        vertical: _isOwner ? 21.5 : 22,
      ),
      decoration: BoxDecoration(
        color: LifeTokens.bgPrimary,
        border: Border.all(
          color: _isOwner ? LifeTokens.inkPrimary : LifeTokens.line,
          width: _isOwner ? 1.5 : 1,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Avatar(
                initial: _initial,
                bg: _isOwner
                    ? LifeTokens.accentSoft
                    : LifeTokens.bgInset,
                fg: _isOwner ? LifeTokens.accent : LifeTokens.domainHealth,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(member.userId.substring(0, member.userId.length > 12 ? 12 : member.userId.length),
                        style: LifeType.h2(context).copyWith(fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(l10n.settingsHouseholdRoleQuoted(_roleLabel(l10n)),
                        style: LifeType.aiVoice(context).copyWith(
                          fontSize: 13,
                          color: LifeTokens.inkTertiary,
                        )),
                  ],
                ),
              ),
              Text(
                l10n.settingsHouseholdMemberSince(
                    member.joinedAt.toLocal().toIso8601String().substring(0, 7)),
                style: LifeType.numCaption(context).copyWith(
                  fontSize: 10.5,
                  color: LifeTokens.inkTertiary,
                  height: 1.4,
                ),
                textAlign: TextAlign.right,
              ),
            ],
          ),
          const SizedBox(height: 18),
          // Gerçek paylaşım bayrakları (eskiden 4 sabit satır çiziliyor,
          // dokunuş yalnız widget state'ini değiştiriyordu).
          for (final d in const [
            LifeDomain.finance,
            LifeDomain.education, // takvim
            LifeDomain.life,
            LifeDomain.health,
          ])
            _ShareRow(
              domain: d,
              level: l10n.settingsHouseholdShareLevelReadOnly,
              on: _flagFor(d),
              editable: isMe && onShareChanged != null,
              onChanged: (v) => onShareChanged!(_withFlag(d, v)),
            ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String initial;
  final Color bg;
  final Color fg;
  const _Avatar({required this.initial, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: LifeType.h2(context).copyWith(fontSize: 19, color: fg),
      ),
    );
  }
}

class _ShareRow extends StatefulWidget {
  final LifeDomain domain;
  final String level;
  final bool on;

  /// Yalnız kullanıcının KENDİ üyelik satırı düzenlenebilir.
  final bool editable;

  /// Gerçek yazımı yapan geri çağrı (null → salt-okuma satır).
  final Future<void> Function(bool value)? onChanged;

  const _ShareRow({
    required this.domain,
    required this.level,
    required this.on,
    this.editable = false,
    this.onChanged,
  });

  @override
  State<_ShareRow> createState() => _ShareRowState();
}

class _ShareRowState extends State<_ShareRow> {
  late bool _on;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _on = widget.on;
  }

  @override
  void didUpdateWidget(covariant _ShareRow old) {
    super.didUpdateWidget(old);
    // Sunucudan taze veri gelince (ör. başka cihazdan değişti) satır uyum
    // sağlar; eskiden yalnız initState'te okunuyordu.
    if (!_busy && old.on != widget.on) _on = widget.on;
  }

  /// Optimistic UI + gerçek yazım. Yazım başarısızsa anahtar GERİ ALINIR —
  /// kullanıcı kaydolmamış bir tercihi kaydolmuş sanmaz.
  Future<void> _toggle() async {
    if (!widget.editable || _busy) return;
    final next = !_on;
    setState(() {
      _on = next;
      _busy = true;
    });
    try {
      await widget.onChanged!(next);
    } catch (_) {
      if (mounted) setState(() => _on = !next);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _domainLabel(AppLocalizations l10n) {
    switch (widget.domain) {
      case LifeDomain.finance:
        return l10n.settingsDomainFinance;
      case LifeDomain.life:
        return l10n.settingsDomainLife;
      case LifeDomain.health:
        return l10n.settingsDomainHealth;
      case LifeDomain.vehicle:
        return l10n.settingsDomainVehicle;
      case LifeDomain.education:
        return l10n.settingsDomainCalendar;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: LifeTokens.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  _domainLabel(l10n),
                  style: LifeType.numCaption(context).copyWith(
                    fontSize: 11,
                    letterSpacing: 0.08 * 11,
                    color: _on
                        ? LifeTokens.domain(widget.domain)
                        : LifeTokens.inkTertiary,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _on ? widget.level : l10n.settingsHouseholdShareNotShared,
                  style: LifeType.aiVoice(context).copyWith(
                    fontSize: 12,
                    color: _on
                        ? LifeTokens.inkTertiary
                        : LifeTokens.inkTertiary,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: widget.editable ? _toggle : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: _on ? LifeTokens.inkPrimary : LifeTokens.bgInset,
                border: Border.all(
                  color: _on ? LifeTokens.inkPrimary : LifeTokens.line,
                ),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _on ? LifeTokens.bgPrimary : LifeTokens.inkTertiary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InviteCard extends StatelessWidget {
  final String? code;
  final bool loading;
  final VoidCallback onGenerate;

  const _InviteCard({
    required this.code,
    required this.loading,
    required this.onGenerate,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (code == null) {
      return GestureDetector(
        onTap: loading ? null : onGenerate,
        child: DottedBorderContainer(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      loading
                          ? l10n.settingsHouseholdGenerateInviteLoading
                          : l10n.settingsHouseholdGenerateInvite,
                      style: LifeType.h2(context).copyWith(fontSize: 16),
                    ),
                    const SizedBox(width: 4),
                    Text('→',
                        style: LifeType.body(context).copyWith(
                          color: LifeTokens.inkTertiary,
                          fontSize: 14,
                        )),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.settingsHouseholdInviteHintQuote,
                  style: LifeType.aiVoice(context).copyWith(
                    fontSize: 13,
                    color: LifeTokens.inkTertiary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      decoration: BoxDecoration(
        color: LifeTokens.accentSoft,
        border: Border.all(color: LifeTokens.accent),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.settingsHouseholdShareCodeQuote,
            textAlign: TextAlign.center,
            style: LifeType.aiVoice(context).copyWith(
              fontSize: 14,
              color: LifeTokens.inkSecondary,
            ),
          ),
          const SizedBox(height: 18),
          SelectableText(
            code!.replaceAllMapped(
              RegExp(r'(.{3})'),
              (m) => '${m.group(0)} · ',
            ).trimRight().replaceAll(RegExp(r'·\s*$'), ''),
            textAlign: TextAlign.center,
            style: LifeType.numLarge(context).copyWith(
              fontSize: 28,
              letterSpacing: 0.12 * 28,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.settingsHouseholdCodeValid72h,
            textAlign: TextAlign.center,
            style: LifeType.numCaption(context).copyWith(
              fontSize: 11,
              color: LifeTokens.inkSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _copyCode(context, code!),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: LifeTokens.inkPrimary,
                    side: const BorderSide(color: LifeTokens.inkPrimary),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(l10n.settingsHouseholdCopyButton),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  // share_plus is not a dependency, so "Share" falls back to
                  // copying the invite code to the clipboard.
                  onPressed: () => _copyCode(context, code!),
                  style: FilledButton.styleFrom(
                    backgroundColor: LifeTokens.inkPrimary,
                    foregroundColor: LifeTokens.bgPrimary,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(l10n.settingsHouseholdShareButton),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _copyCode(BuildContext context, String code) {
    final l10n = AppLocalizations.of(context)!;
    Clipboard.setData(ClipboardData(text: code));
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(l10n.settingsHouseholdCodeCopiedSnack)),
      );
  }
}

class DottedBorderContainer extends StatelessWidget {
  final Widget child;
  const DottedBorderContainer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorderPainter(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: child,
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = LifeTokens.line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const dash = 4.0;
    const gap = 3.0;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(14),
    );
    final path = Path()..addRRect(rrect);
    final metrics = path.computeMetrics().toList();
    for (final m in metrics) {
      double dist = 0;
      while (dist < m.length) {
        final next = (dist + dash).clamp(0.0, m.length);
        canvas.drawPath(m.extractPath(dist, next), paint);
        dist = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
