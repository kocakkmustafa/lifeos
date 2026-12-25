import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/app_lock_providers.dart';
import 'package:lifeos/core/security/app_lock.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Uygulama kilidi kapısı. Kilit açıksa soğuk açılışta ve ön planın ilk
/// kaybından (`inactive` dahil, kendi istemimiz hariç) [kAppLockGrace]'ten
/// uzun süre sonra dönüşte içeriği gizler ve sistem doğrulamasını ister.
///
/// İçerik ağaçta KALIR (durum kaybolmaz) ama kilitliyken boyanmaz, dokunuş
/// almaz ve erişilebilirlik ağacına girmez. Cihazda doğrulama yöntemi
/// kalmadıysa kilit kullanıcıyı kendi verisinden dışarıda bırakmaz.
///
/// Arka plana geçişte uygulama değiştirici önizlemesini gizleyen boş bir örtü
/// çizilir: kilit açıksa iOS ve Android'de `inactive`te (kareler sürerken,
/// önizleme anlık görüntüsünden önce); kilit kapalıysa yalnız `hidden/paused`
/// (en iyi çaba; Android'de kare üretimi kapalı olduğundan önizlemeyi
/// güvenceye almaz). Android önizlemesini kilitten bağımsız olarak yerel taraf
/// örter (L2-027, `RecentsPreviewGuard.kt`: 13 ve üstünde sistem anahtarı;
/// altında yalnız en iyi çaba yerel örtü, kalanlar orada yazılı). `resumed`'da kalkar. Örtü anlamsal düğüm taşımaz;
/// içerik semantiği yalnız kilitliyken sökülür. Ekran görüntüsü engellenmez.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child, this.clock});

  final Widget child;

  /// Testler için saat.
  final DateTime Function()? clock;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate>
    with WidgetsBindingObserver {
  bool _locked = false;

  /// Uygulama ön planda değilken (uygulama değiştirici önizlemesi dahil)
  /// içeriği örter. Kilit ayarından bağımsızdır.
  bool _covered = false;
  bool _coldStartApplied = false;
  bool _authInFlight = false;
  DateTime? _backgroundedAt;

  DateTime _now() => (widget.clock ?? DateTime.now)();

  bool get _enabled => ref.read(appLockEnabledProvider).value ?? false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.listenManual<AsyncValue<bool>>(appLockEnabledProvider, (prev, next) {
      final enabled = next.value;
      if (enabled == null || _coldStartApplied) return;
      _coldStartApplied = true;
      if (!enabled) return;
      // Soğuk açılış: tercih okununca bir kez kilitle.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => _locked = true);
        _tryUnlock();
      });
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        _backgroundedAt ??= _now();
        if (!_covered) setState(() => _covered = true);
      case AppLifecycleState.resumed:
        final since = _backgroundedAt;
        _backgroundedAt = null;
        final relock =
            _enabled &&
            since != null &&
            _now().difference(since) >= kAppLockGrace;
        setState(() {
          _covered = false;
          if (relock) _locked = true;
        });
        // Yeni istem yalnız süre aşıldığında; Face ID iptali (inactive →
        // resumed) istem döngüsü açmaz. Elle "Kilidi aç" düğmesi durur.
        if (relock) _tryUnlock();
      case AppLifecycleState.inactive:
        // iOS ve Android: önizleme anlık görüntüsünden ÖNCE kareler hâlâ
        // üretilirken (`inactive`) örtü çizilmelidir; `hidden/paused`ta Flutter
        // kare üretimini kapatır, orada çağrılan setState boyanmaz. Ama izin
        // diyaloğu, gelen arama ve çoklu pencere de `inactive` yapar; bu
        // yüzden yalnız kilit açıkken örtülür (kilit kapalıysa en iyi çaba:
        // `hidden/paused`; Android önizlemesini yerel `RecentsPreviewGuard`
        // örter). Kendi doğrulama istemimiz sırasında
        // örtü çizilmez.
        //
        // Süre ön planın İLK kaybında başlar, `inactive` dahil: Android'de
        // son uygulamalar listesinden dönüş `paused` vermeyebilir. Arama ya
        // da izin diyaloğu 30 sn'yi aşarsa kilit istenir (güvenli taraf).
        // Kendi istemimiz (Face ID/PIN) uçuştayken sayılmaz: döngü olmaz.
        if (_authInFlight) return;
        _backgroundedAt ??= _now();
        if (_enabled && !_covered) {
          setState(() => _covered = true);
        }
      case AppLifecycleState.detached:
        break;
    }
  }

  Future<void> _tryUnlock() async {
    if (_authInFlight || !mounted) return;
    _authInFlight = true;
    try {
      final auth = ref.read(appLockAuthenticatorProvider);
      final reason = AppLocalizations.of(context)!.appLockReason;
      if (!await auth.canAuthenticate()) {
        if (mounted) setState(() => _locked = false);
        return;
      }
      final outcome = await auth.authenticate(reason);
      if (!mounted) return;
      if (outcome != AppLockOutcome.failed) {
        setState(() => _locked = false);
      }
    } finally {
      _authInFlight = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: _locked,
          child: TickerMode(
            enabled: !_locked,
            child: ExcludeSemantics(excluding: _locked, child: widget.child),
          ),
        ),
        if (_locked) _LockScreen(onUnlock: _tryUnlock),
        if (_covered && !_locked) const _PrivacyCover(),
      ],
    );
  }
}

/// Arka plana geçişte uygulama değiştiricide görünen önizlemeyi örter.
/// Metin ve anlamsal düğüm taşımaz: ekran okuyucuya içerik sızdırmaz.
class _PrivacyCover extends StatelessWidget {
  const _PrivacyCover();

  @override
  Widget build(BuildContext context) {
    final palette = LifePalette.of(context);
    return ExcludeSemantics(
      child: ColoredBox(
        key: const ValueKey('app-privacy-cover'),
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Center(
          child: Icon(
            Icons.lock_outline,
            size: 40,
            color: palette.inkSecondary,
          ),
        ),
      ),
    );
  }
}

class _LockScreen extends StatelessWidget {
  const _LockScreen({required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = LifePalette.of(context);
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(LifeTokens.space5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_outline, size: 40, color: palette.inkSecondary),
                const SizedBox(height: LifeTokens.space3),
                Text(
                  l10n.appLockTitle,
                  style: LifeType.h2(context),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: LifeTokens.space2),
                Text(
                  l10n.appLockSubtitle,
                  style: LifeType.caption(context),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: LifeTokens.space4),
                FilledButton(
                  onPressed: onUnlock,
                  child: Text(l10n.appLockUnlock),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
