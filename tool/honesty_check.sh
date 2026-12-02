#!/bin/bash
# Honesty gate (FAZ 2.3) — catches the regression classes that repeatedly
# slipped past `analyze` + the test suite: fabricated data, dead buttons,
# resurrected fake screens, and creeping hardcoded design colors.
# Companion to tool/architecture_check.sh; both run in CI on every PR/push.
#
# Requires ripgrep (rg). Exit 1 on any hard violation.

echo "🔍 Running Honesty Check..."

FAIL=0

# ── (0) ARB dosyaları geçerli JSON mu? ──────────────────────────────────────
# 2026-07-29 (DEFTER L-090): `lib/l10n/app_en.arb` 2026-07-27'den (818e1dc)
# beri BOZUK JSON'dı (başıboş `},`) — yani `flutter gen-l10n` ana dalda
# ÇALIŞMIYORDU ve o tarihten sonra eklenen hiçbir çeviri anahtarı üretilmiş
# dosyalara geçemezdi. Kimse fark etmedi çünkü tüm kapılar ÜRETİLMİŞ
# `app_localizations*.dart` dosyalarını OKUYOR, üretimi hiç DENEMİYORDU.
# Bu blok o boşluğu kapatır: kaynak ARB'ler ayrıştırılamıyorsa kapı kırılır.
echo "Checking ARB files parse as JSON..."
for arb in lib/l10n/*.arb; do
  if ! python3 -c "import json,sys; json.load(open(sys.argv[1]))" "${arb}" 2>/dev/null; then
    echo "❌ ${arb} is not valid JSON — flutter gen-l10n cannot run."
    python3 -c "import json,sys; json.load(open(sys.argv[1]))" "${arb}" 2>&1 | tail -1
    FAIL=1
  fi
done

# ── (1) Fabricated biometrics ───────────────────────────────────────────────
# A non-zero numeric literal assigned to a biometric input param is the exact
# systemStrain/overtraining regression (restingHR: 62, hrvCurrent: 55, ...).
# Honest code reads real providers, or passes 0 (no contribution) / null.
echo "Checking for fabricated biometric constants..."
# NOT: rg çağrılarına açık `lib` yolu verilir — yol argümanı olmayan rg,
# stdin bir pipe olduğunda (CI/araç kabukları) dosya taramak yerine hiç
# kapanmayan stdin'i okumaya geçip SONSUZ ASILIR (2026-07-24 kök-neden).
if rg -n --glob 'lib/features/**' -g '!*_test.dart' \
    -e '(restingHR(Current|Baseline)?|hrvCurrent|hrvBaseline|baselineHRV|baselineRHR|currentWeekLoad|previousWeekLoad)\s*:\s*[1-9][0-9.]*' lib; then
  echo "❌ Hardcoded biometric value passed to a health computation (fabricated data)."
  FAIL=1
fi

# ── (2) Dead buttons ────────────────────────────────────────────────────────
# Empty tap/press handlers = a control that looks live but does nothing.
echo "Checking for dead (empty) tap/press handlers..."
if rg -nU --glob 'lib/**' -g '!*_test.dart' \
    -e 'on(Pressed|Tap|Cta)\s*:\s*\(\s*\)\s*(async\s*)?\{\s*\}' lib; then
  echo "❌ Empty onPressed/onTap/onCta handler (dead button)."
  FAIL=1
fi

# ── (3) Resurrected fake health-connect screen ──────────────────────────────
# Deleted in FAZ 1.2 (permission always true, sync no-op). The real path is the
# HealthConnectCard widget → healthSyncProvider. This must not come back.
echo "Checking the fake /health/connect screen has not returned..."
if rg -n -g '!*_test.dart' -e 'HealthConnectScreen|/health/connect' lib/; then
  echo "❌ The fake /health/connect screen/route is back — use the real HealthConnectCard flow."
  FAIL=1
fi

# ── (4) Design-token color ratchet ──────────────────────────────────────────
# Named Colors.* outside the token/bridge files must not INCREASE beyond the
# current baseline. FAZ 4 lowers this number as leaks are migrated to LifeTokens;
# never raise it — that's how the design system erodes.
echo "Checking Colors.* leak ratchet..."
BASELINE=2
CURRENT=$(rg -n -g '!tokens.dart' -g '!glass_theme.dart' -g '!*_test.dart' \
    -e 'Colors\.(white|black|red|green|blue|grey|gray|amber|orange|yellow|purple|teal|cyan|pink|indigo|deepPurple|deepOrange|lightBlue|lightGreen|lime|brown)([0-9]{2,3})?' \
    lib/features lib/shared | wc -l | tr -d ' ')
echo "   Colors.* leaks: ${CURRENT} (baseline ${BASELINE})"
if [ "${CURRENT}" -gt "${BASELINE}" ]; then
  echo "❌ Colors.* leaks increased (${CURRENT} > ${BASELINE}). Use LifeTokens.* instead."
  FAIL=1
elif [ "${CURRENT}" -lt "${BASELINE}" ]; then
  echo "   ↓ Leaks reduced below baseline — lower BASELINE in tool/honesty_check.sh to ${CURRENT} to lock the gain."
fi

# ── (5) Premium / paywall reachability (R14 ratchet) ────────────────────────
# These routes sell premium value (or ship a free feature) that was orphaned on
# live iOS — defined but with NO UI nav entry, so a paying user couldn't open
# them. Each must keep >=1 push/go nav source OUTSIDE the route-definition files.
echo "Checking premium/orphan-fixed routes stay reachable..."
# /today/health/hydration (DEFTER L-014, 2026-07-25): su ekranı ORPHAN'dı —
# route tanımlıydı ama hiçbir nav kaynağı yoktu, dolayısıyla onboarding'in
# ilk su logu ve L3 hızlı-girişinin 'su 500' kaydı kullanıcıya HİÇ
# görünmüyordu. Today su kartı giriş kapısı oldu; ratchet geri düşmeyi engeller.
# /education/books (DEFTER L-045, 2026-07-27): eğitim hub'ı "Yeni kitap ·
# Okuma listesine ekle" diyor. Rota artık Courses(type='book') görünümüne
# bağlı ve GERÇEK bir ekleme yolu taşıyor; hub satırı sökülürse vaat de,
# tek giriş kapısı da kaybolur — ratchet bunu yakalar.
#
# ⚠️ 2026-07-27 (L-045) — bu blok ÖNCEDEN KIRILAMIYORDU. Desen
# `context.push('/x')|'/x'` idi; ikinci alternatif rotanın adının lib içinde
# HERHANGİ bir yerde — bir yorum satırında bile — geçmesini yeterli sayıyordu.
# Kapıyı kırma denemesinde nav satırı söküldüğü hâlde kapı YEŞİL kaldı.
# Artık yalnız GERÇEK bir gezinme kaynağı sayılır: `context.push/go/
# pushReplacement('/x')` ya da hub satırı `route: '/x'`. Yorum satırları
# elenir — yoruma yazılmış bir rota kullanıcıyı hiçbir yere götürmez.
# 2026-07-29 (kapsamlı tarama) — ÜÇ rota ratchet'e alındı. Hepsi GERÇEK veri
# gösteriyordu ama hiçbir nav kaynağı yoktu:
#   /today/lifecenter (hizalama skorunun TEK manuel besleme kanalı)
#   /life/lifestyle (günlükten otomatik dolan hub)
#   /templates (şablon tarayıcı — ayrıca /today/health/program/* ekranlarının
#               tek giriş kapısı; sökülürse üç ekran birden öksüz kalır)
# NOT (adversarial tur düzeltmesi): /health/bloodwork/marker/:id de bu turda
# bağlandı ama PARAMETRELİ rota olduğu için literal-eşleşmeli bu kapıya
# ALINAMAZ (L-066 sınırı). Onun koruması `bloodwork_screen`'deki satır
# tıklaması; ayrı bir sözleşme testi gerekirse orada yazılmalı.
# 2026-12-03 (LIFE-006): 2026-11-18 "Gümüş Erik" yeniden giydirmesi ve `dart format`
# gezinmeyi satır yardımcılarına/listelere taşıdı: `row(başlık, alt, '/x')`,
# `(etiket, '/x')` kayıtları ve tek satırlık `'/x',` argümanı (örn. life_dashboard
# `row(...)`, education `_ToolLinks`; ikisi de `context.push(route)` çağırır). Eski desen
# bunları görmüyordu → 5 rota yanlış "öksüz" göründü. İki desen eklendi: (a) virgülden
# sonra gelen konumsal argüman, (b) tek başına `'/x',` satırı. Yorum satırları yine
# elenir ve rota tanım dosyaları yine sayılmaz (L-045 sertliği korunur).
#
# KNOWN_ORPHANS: GERÇEK öksüz rotalar (kod incelemesiyle doğrulandı, 2026-12-03).
# Gümüş Erik (f262e679 UI-03 ve c2e86e57 UI-04, 2026-11-18) bu rotaların giriş
# satırlarını kaldırdı: /health/analytics (PremiumFeature.advancedAnalytics kapılı
# ekran; sağlık ekranındaki satır kalktı) ve /today/health/hydration (su girişi
# sohbete taşındı). Kapı bunları kırmızı bırakmaz ama SESSİZ da geçmez: her koşuda
# ⚠️ satırı basar. Çözüm kapıyı gevşetmek değil, Arayüz kolunun ya girişi geri
# koyması ya da rotayı/ekranı ve satış vaadini kaldırmasıdır (ürün kararı; LIFE-006
# bulgusu, sahibi Arayüz, bilet Yönetim'de). Çözülünce rota bu listeden çıkarılır.
KNOWN_ORPHANS=" /health/analytics /today/health/hydration "
for route in /monthly /weekly /ai-journal /health/analytics /education/analytics /today/health/hydration /education/books /today/lifecenter /life/lifestyle /templates; do
  hits=$(rg -n --no-heading -g '!lib/app/routes/**' -g '!lib/app/router.dart' -g '!*_test.dart' \
      -e "context\.(push|go|pushReplacement)\('${route}'\)" \
      -e "route:[[:space:]]*'${route}'" \
      -e ",[[:space:]]*'${route}'[,)]" \
      -e "^[[:space:]]*'${route}',[[:space:]]*\$" \
      lib 2>/dev/null | rg -cv '^[^:]*:[0-9]+:[[:space:]]*//' || true)
  hits=${hits:-0}
  if [ "${hits}" -eq 0 ]; then
    case "${KNOWN_ORPHANS}" in
      *" ${route} "*)
        echo "⚠️  Route ${route} is a KNOWN orphan (no UI nav source; owner: Arayüz, ticket pending) — not failing, still open."
        ;;
      *)
        echo "❌ Route ${route} has no UI nav source — orphaned again (R14: premium sold but unreachable)."
        FAIL=1
        ;;
    esac
  fi
done

# ── (6) Hardcoded demo/mock CONTENT in screens ─────────────────────────────
# 2026-07-25 canlı UI turu: finance quick-entry ekranı tasarım mock'undan
# devralınan sahte verilerle canlıya çıkmıştı — "Migros · Akmerkez",
# "Garanti · Bonus", ön-dolu ₺342,50 ve KONUM'a dayalı olduğu iddia edilen
# (öyle bir yetenek/izin YOK) bir AI kategori kartı. Bu kapı route ve renk
# sızıntısına bakıyordu, İÇERİK mock'unu görmüyordu — bu blok o boşluğu kapatır.
# Gerçek marka adları demo verisi olarak ekran kodunda ASLA gömülü olmamalı;
# gerekiyorsa l10n + kullanıcı verisinden gelir.
echo "Checking screens for hardcoded demo/brand content..."
# Match complete names: Turkish "Getiriler" means returns, not the Getir brand.
# ripgrep's Unicode word boundaries still detect each standalone brand name.
BRANDS='\b(Migros|Akmerkez|Garanti · Bonus|Yapı Kredi|İş Bankası|Ziraat|Starbucks|Trendyol|Getir)\b'
brand_hits=$(rg -n -g 'lib/features/**/*.dart' -g '!*_test.dart' \
    "'[^']*(${BRANDS})[^']*'" lib 2>/dev/null | wc -l | tr -d ' ')
if [ "${brand_hits}" -ne 0 ]; then
  echo "❌ Hardcoded brand/demo content found in feature screens:"
  rg -n -g 'lib/features/**/*.dart' -g '!*_test.dart' "'[^']*(${BRANDS})[^']*'" lib 2>/dev/null | head -10
  echo "   Screens must show REAL user data (or an honest empty state) — never demo fixtures."
  FAIL=1
fi

if [ "${FAIL}" -eq 1 ]; then
  echo ""
  echo "🚫 HONESTY VIOLATION DETECTED. Fix before committing."
  exit 1
else
  echo "✅ Honesty clean."
fi
