/// L2-164 — the two assistant permissions of the signed-in owner in
/// Settings: saving words said to Siri, and asking it a memory question.
/// Each has its own switch, off until the owner turns it on. After an
/// account change the switch shows the new owner's choice.
library;

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/assistant_permission_providers.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/assistant/assistant_permission_store.dart';
import 'package:lifeos/domain/quick_intent/quick_intent_switch.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/features/settings/appearance_preferences.dart'
    show lifeSwitchTheme;

class AssistantPermissionRow extends ConsumerStatefulWidget {
  const AssistantPermissionRow({
    super.key,
    required this.permission,
    this.divider = true,
  });

  final AssistantPermission permission;
  final bool divider;

  @override
  ConsumerState<AssistantPermissionRow> createState() =>
      _AssistantPermissionRowState();
}

class _AssistantPermissionRowState
    extends ConsumerState<AssistantPermissionRow> {
  late String _scope;
  late bool _value;
  bool _busy = false;

  AssistantPermissionStore get _store =>
      ref.read(assistantPermissionStoreProvider);

  @override
  void initState() {
    super.initState();
    _load();
    ScopeService.changes.addListener(_ownerChanged);
  }

  @override
  void dispose() {
    ScopeService.changes.removeListener(_ownerChanged);
    super.dispose();
  }

  void _load() {
    _scope = ScopeService.currentScope();
    _value = _store.allowed(widget.permission, scope: _scope);
  }

  void _ownerChanged() {
    if (mounted) setState(_load);
  }

  Future<void> _toggle(bool next) async {
    if (_busy) return;
    final scope = _scope;
    setState(() => _busy = true);
    try {
      await _store.set(widget.permission, next, scope: scope);
      if (mounted && scope == _scope) setState(() => _value = next);
    } on Object {
      // Not stored: the switch keeps what is stored.
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final memory = widget.permission == AssistantPermission.memory;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: widget.divider
            ? Border(bottom: BorderSide(color: p.line))
            : null,
      ),
      child: Theme(
        data: Theme.of(context).copyWith(switchTheme: lifeSwitchTheme(p)),
        child: SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(
            memory
                ? l10n.assistantMemorySettingTitle
                : l10n.assistantSaveSettingTitle,
            style: LifeType.body(context),
          ),
          subtitle: Text(
            memory
                ? l10n.assistantMemorySettingSub
                : l10n.assistantSaveSettingSub,
            style: LifeType.caption(context),
          ),
          value: _value,
          onChanged: _busy ? null : _toggle,
        ),
      ),
    );
  }
}

/// Whether Settings shows the two rows: only on an iPhone and only while the
/// assistant's intents are switched on.
bool get showAssistantPermissions =>
    kQuickIntents && defaultTargetPlatform == TargetPlatform.iOS;
