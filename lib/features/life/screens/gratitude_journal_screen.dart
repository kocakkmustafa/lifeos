import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/life/gratitude` — Claude Design V2.
///
/// 1:1 port of `Life Sub-Screens.html` → screen-gratitude. Hero "Bugünün
/// şükranı." + italic AI line, italic placeholder, 3 numbered textareas
/// (Fraunces 15px), terracotta "Kaydet" chip + ghost "Atla", weekly
/// streak footer.
class GratitudeJournalScreen extends ConsumerStatefulWidget {
  const GratitudeJournalScreen({super.key});

  @override
  ConsumerState<GratitudeJournalScreen> createState() =>
      _GratitudeJournalScreenState();
}

class _GratitudeJournalScreenState
    extends ConsumerState<GratitudeJournalScreen> {
  final _c1 = TextEditingController();
  final _c2 = TextEditingController();
  final _c3 = TextEditingController();

  /// Gratitude entries are private journal content, so they are persisted in
  /// the platform keychain / Keystore rather than plaintext SharedPreferences.
  static const FlutterSecureStorage _secure = FlutterSecureStorage(
    aOptions: AndroidOptions(),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  String _key(String day, int line) => 'gratitude_${day}_l$line';

  Future<void> _load() async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    await _migratePlaintextIfNeeded(today);
    _c1.text = await _secure.read(key: _key(today, 1)) ?? '';
    _c2.text = await _secure.read(key: _key(today, 2)) ?? '';
    _c3.text = await _secure.read(key: _key(today, 3)) ?? '';
    if (mounted) setState(() {});
  }

  /// One-time migration: move any pre-existing plaintext gratitude entries for
  /// [day] out of SharedPreferences into secure storage, then delete the
  /// plaintext copies. No data loss; safe to run on every load.
  Future<void> _migratePlaintextIfNeeded(String day) async {
    final prefs = await SharedPreferences.getInstance();
    for (var line = 1; line <= 3; line++) {
      final prefKey = _key(day, line);
      final legacy = prefs.getString(prefKey);
      if (legacy == null) continue;
      // Only seed secure storage if it doesn't already hold a value, so a
      // freshly saved (secure) entry is never overwritten by stale plaintext.
      if (await _secure.read(key: prefKey) == null) {
        await _secure.write(key: prefKey, value: legacy);
      }
      await prefs.remove(prefKey);
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final today = DateTime.now().toIso8601String().substring(0, 10);
      await _secure.write(key: _key(today, 1), value: _c1.text.trim());
      await _secure.write(key: _key(today, 2), value: _c2.text.trim());
      await _secure.write(key: _key(today, 3), value: _c3.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.lifeGratitudeSaved),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _c1.dispose();
    _c2.dispose();
    _c3.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.lifeTopBarGratitude,
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            AppLocalizations.of(context)!.lifeGratitudeTitle,
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.only(left: 14),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: LifePalette.of(context).accent,
                  width: 2,
                ),
              ),
            ),
            child: Text(
              '"Bunu 47 gündür sürdürüyorsun. Şükran yazdığın günlerde mood ortalama +1.2 yüksek."',
              style: LifeType.aiVoice(context).copyWith(fontSize: 16),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            AppLocalizations.of(context)!.lifeGratitudePrompt,
            style: LifeType.aiVoice(context).copyWith(fontSize: 16),
          ),
          const SizedBox(height: 24),
          _row(
            context,
            '01',
            _c1,
            hint: AppLocalizations.of(context)!.lifeGratitudeHint1,
          ),
          _row(
            context,
            '02',
            _c2,
            hint: AppLocalizations.of(context)!.lifeGratitudeHint2,
          ),
          _row(
            context,
            '03',
            _c3,
            hint: AppLocalizations.of(context)!.lifeGratitudeHint3,
            isLast: true,
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: LifePalette.of(context).accent,
                  foregroundColor: LifePalette.of(context).bgPrimary,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 12,
                  ),
                ),
                child: Text(
                  _saving ? '…' : AppLocalizations.of(context)!.lifeSave,
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: () => Navigator.of(context).maybePop(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: LifePalette.of(context).inkSecondary,
                  side: BorderSide(color: LifePalette.of(context).line),
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 12,
                  ),
                ),
                child: Text(AppLocalizations.of(context)!.lifeGratitudeSkip),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.only(top: 18),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: LifePalette.of(context).line),
              ),
            ),
            child: Text.rich(
              TextSpan(
                style: LifeType.caption(context).copyWith(fontSize: 12),
                children: [
                  TextSpan(
                    text: 'Bu hafta: ',
                    style: TextStyle(
                      color: LifePalette.of(context).inkSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const TextSpan(
                    text: '5/7 gün şükran yazdın. Pazartesi + Cuma atladın.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(
            AppLocalizations.of(context)!.lifeGratitudeLast7DaysPattern,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 10),
          Text(
            '"Çoğunluk \'eş\', \'sabah\', \'kitap\', \'yürüyüş\' geçiyor. Tekrar eden insanlar ve anlar — fark ettin mi?"',
            style: LifeType.aiVoice(context).copyWith(fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    String num,
    TextEditingController c, {
    required String hint,
    bool isLast = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: LifePalette.of(context).line),
          bottom: isLast
              ? BorderSide(color: LifePalette.of(context).line)
              : BorderSide.none,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                num,
                style: LifeType.numCaption(context).copyWith(
                  fontSize: 14,
                  color: LifePalette.of(context).inkTertiary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: TextField(
              controller: c,
              maxLines: null,
              minLines: 1,
              style: LifeType.aiVoice(context).copyWith(
                fontSize: 15,
                fontStyle: c.text.isEmpty ? FontStyle.italic : FontStyle.normal,
                color: LifePalette.of(context).inkPrimary,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: LifeType.aiVoice(context).copyWith(
                  fontSize: 15,
                  color: LifePalette.of(context).inkTertiary,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
        ],
      ),
    );
  }
}
