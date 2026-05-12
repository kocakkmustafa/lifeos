import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/household_service.dart';
import 'package:lifeos/domain/household/household_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Settings entry point for the couples / shared-household feature.
///
/// Shows the list of households the user belongs to, lets them create a
/// new one, generate a single-use invitation code, or join via a code
/// they received out-of-band. Per-member share toggles live one level
/// deeper (tap a household → [_HouseholdDetailScreen]).
class HouseholdScreen extends ConsumerWidget {
  const HouseholdScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(myHouseholdsProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: const Text('Household')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('${l10n.error}: $e'),
          ),
        ),
        data: (households) => ListView(
          children: [
            const SizedBox(height: 12),
            for (final h in households)
              ListTile(
                leading: const Icon(Icons.home_outlined),
                title: Text(h.name),
                subtitle: Text(
                  'Created ${h.createdAt.toLocal().toIso8601String().substring(0, 10)}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => _HouseholdDetailScreen(household: h),
                  ),
                ),
              ),
            const Divider(height: 24),
            ListTile(
              leading: const Icon(Icons.add_home_outlined),
              title: const Text('Create a household'),
              onTap: () => _createHousehold(context, ref),
            ),
            ListTile(
              leading: const Icon(Icons.qr_code_2_outlined),
              title: const Text('Join with code'),
              subtitle: const Text('Paste an invitation code (XXX-XXXX)'),
              onTap: () => _joinByCode(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createHousehold(BuildContext context, WidgetRef ref) async {
    final name = await _askText(
      context,
      title: 'Create household',
      hint: 'Home',
    );
    if (name == null) return;
    try {
      await ref.read(householdServiceProvider).create(name: name);
      ref.invalidate(myHouseholdsProvider);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    }
  }

  Future<void> _joinByCode(BuildContext context, WidgetRef ref) async {
    final code = await _askText(
      context,
      title: 'Join with code',
      hint: 'XXX-XXXX',
    );
    if (code == null) return;
    try {
      await ref.read(householdServiceProvider).joinByCode(code.toUpperCase());
      ref.invalidate(myHouseholdsProvider);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Joined household.')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    }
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
        return AlertDialog(
          title: Text(title),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(hintText: hint),
            onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: const Text('OK'),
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

class _HouseholdDetailScreen extends ConsumerStatefulWidget {
  const _HouseholdDetailScreen({required this.household});
  final Household household;

  @override
  ConsumerState<_HouseholdDetailScreen> createState() =>
      _HouseholdDetailScreenState();
}

class _HouseholdDetailScreenState
    extends ConsumerState<_HouseholdDetailScreen> {
  List<HouseholdMember>? _members;
  bool _loading = true;
  String? _error;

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
    try {
      final members =
          await ref.read(householdServiceProvider).members(widget.household.id);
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

  @override
  Widget build(BuildContext context) {
    final household = widget.household;
    return Scaffold(
      appBar: AppBar(title: Text(household.name)),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_error!),
        ),
      );
    }
    return ListView(
      children: [
        const SizedBox(height: 8),
        const ListTile(
          dense: true,
          title: Text('Members'),
        ),
        for (final m in _members ?? const <HouseholdMember>[])
          _MemberTile(member: m, onChanged: _refresh),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.send_outlined),
          title: const Text('Generate invitation code'),
          onTap: _generateInvite,
        ),
      ],
    );
  }

  Future<void> _generateInvite() async {
    try {
      final invite = await ref
          .read(householdServiceProvider)
          .createInvite(widget.household.id);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Share this code'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SelectableText(
                invite.code,
                style: Theme.of(ctx).textTheme.displaySmall,
              ),
              const SizedBox(height: 12),
              Text(
                'Expires ${invite.expiresAt.toLocal().toIso8601String().substring(0, 16)}',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: invite.code));
                Navigator.pop(ctx);
              },
              child: const Text('Copy'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Done'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    }
  }
}

class _MemberTile extends ConsumerWidget {
  const _MemberTile({required this.member, required this.onChanged});

  final HouseholdMember member;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ExpansionTile(
      title: Text(member.role.name.toUpperCase()),
      subtitle: Text(member.userId.substring(0, 8)),
      children: [
        _ShareToggle(
          label: 'Finance',
          value: member.shareFinance,
          onChanged: (v) => _save(ref, member.copyWith(shareFinance: v)),
        ),
        _ShareToggle(
          label: 'Calendar',
          value: member.shareCalendar,
          onChanged: (v) => _save(ref, member.copyWith(shareCalendar: v)),
        ),
        _ShareToggle(
          label: 'Life',
          value: member.shareLife,
          onChanged: (v) => _save(ref, member.copyWith(shareLife: v)),
        ),
        _ShareToggle(
          label: 'Health (sensitive)',
          value: member.shareHealth,
          onChanged: (v) => _save(ref, member.copyWith(shareHealth: v)),
        ),
      ],
    );
  }

  Future<void> _save(WidgetRef ref, HouseholdMember updated) async {
    try {
      await ref.read(householdServiceProvider).updateMyShares(updated);
      onChanged();
    } catch (_) {
      // Surface errors at the screen level; tile stays optimistic.
    }
  }
}

class _ShareToggle extends StatelessWidget {
  const _ShareToggle({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      title: Text(label),
      value: value,
      onChanged: onChanged,
    );
  }
}
