# LifeTokens → ortak tasarım sözleşmesi eşlemesi

Bilet: `CORE-LIFE-01` (bağımlılık: `CORE-P1-01`). Yalnız doküman; kod ve renk değerleri değişmedi.

- Kaynak sembol dosyası: `lib/shared/design/tokens.dart` (`LifeTokens`).
- Ortak sözleşme: vault `40 Referanslar/📑 CORE-P1-01 — Ortak tasarım tokenları (2026-11-08).md` §3. Biçim: doküman + repo eşleme tablosu, paket yok.
- Kural: sözleşme yalnız **rol/ölçek adlarını** paylaşır. Renk değerleri ve marka rengi ortaklaşmaz; LifeOS marka rengi `accent #76558F` (kurucu kararı 2026-11-08, "Uygulama renkleri esas").
- Durum sütunu: **Eşleşir** (ad ve değer sözleşmeyle uyumlu) · **Ad eşleşir, değer farklı** · **Sözleşmede karşılığı yok** · **LifeOS'ta karşılığı yok**.

## 1. space

Sözleşme: `space.1..8` = 4, 8, 12, 16, 22 veya 24, 32, 48, 64 (5. adım kurucu kararı bekliyor).

| Sözleşme adı | `LifeTokens` üyesi | Değer (px) | Durum |
|---|---|---|---|
| `space.1` | `space1` | 4 | Eşleşir |
| `space.2` | `space2` | 8 | Eşleşir |
| `space.3` | `space3` | 12 | Eşleşir |
| `space.4` | `space4` | 16 | Eşleşir |
| `space.5` | `space5` | 22 | Açık karar: sözleşme 22 mi 24 mü bekliyor; LifeOS 22 kullanıyor |
| `space.6` | `space6` | 32 | Eşleşir |
| `space.7` | `space7` | 48 | Eşleşir |
| `space.8` | `space8` | 64 | Eşleşir |

## 2. radius

Sözleşme: `radius.sm/md/lg/xl/pill` = 12, 16, 20, 24, 999.

| Sözleşme adı | `LifeTokens` üyesi | Değer (px) | Durum |
|---|---|---|---|
| `radius.sm` | `radiusSm` | 12 | Eşleşir (chip kenarı) |
| `radius.md` | UNKNOWN | (16) | LifeOS'ta karşılığı yok; en yakın `radiusInput` = 14 (değer farklı, birebir eşleme yapılmadı) |
| `radius.lg` | `radiusCard` | 20 | Eşleşir |
| `radius.xl` | `radiusSheet` | 24 | Eşleşir |
| `radius.pill` | `radiusPill` | 999 | Eşleşir |
| (yok) | `radiusInput` | 14 | Sözleşmede karşılığı yok; LifeOS'a özel |

## 3. motion

Sözleşme: `motion.fast/base/slow` = 120, 200, 320 ms; `motion.ease.soft` = `cubic-bezier(0.16,1,0.3,1)`; `motion.reduced` = süre 0/1 ms, zorunlu.

| Sözleşme adı | `LifeTokens` üyesi | Değer | Durum |
|---|---|---|---|
| `motion.fast` | `motionFast` | 120 ms | Eşleşir |
| `motion.base` | `motionBase` | 200 ms | Eşleşir |
| `motion.slow` | UNKNOWN | (320 ms) | LifeOS'ta karşılığı yok |
| `motion.ease.soft` | `motionEase` | `Curves.easeOut` | Ad eşleşir, değer farklı: sözleşme `cubic-bezier(0.16,1,0.3,1)`, LifeOS `Curves.easeOut`; bu bilette değiştirilmedi |
| `motion.reduced` | UNKNOWN | (0/1 ms) | `LifeTokens` içinde yok; `tokens.dart` kapsamında doğrulanmadı |

## 4. color.role

Sözleşme: `color.role.success/warning/danger/info/focus/on-primary/surface/text-muted` (yalnız rol adı; hex her üründe kendi paletinden).

| Sözleşme rolü | `LifeTokens` üyesi | Değer | Durum |
|---|---|---|---|
| `color.role.success` | `success` | `#49745F` | Eşleşir (sage) |
| `color.role.warning` | `warning` | `#8A642C` | Eşleşir (amber) |
| `color.role.danger` | `danger` | `#A54555` | Eşleşir (muted red) |
| `color.role.info` | UNKNOWN | — | LifeOS'ta karşılığı yok |
| `color.role.focus` | UNKNOWN | — | LifeOS'ta karşılığı yok |
| `color.role.on-primary` | `onAccent` | `#FFFFFF` | Eşleşir (LifeOS'ta "primary" = `accent`) |
| `color.role.surface` | `bgPrimary` (zemin), `bgElevated` (yükselmiş yüzey) | `#F4F2F7`, `#FAF8FD` | Eşleşir; hangisinin temel `surface` olduğu sözleşmede tanımsız, ikisi de listelendi |
| `color.role.text-muted` | `inkTertiary` (ikincil: `inkSecondary`) | `#70677D` (`#62596F`) | Eşleşir; sözleşme tek rol veriyor, iki kademe listelendi |

Sözleşmede rolü olmayan, LifeOS'a özel renk üyeleri (marka-özel; ortaklaştırılmaz):

| Grup | `LifeTokens` üyeleri | Not |
|---|---|---|
| Birincil/vurgu | `accent` `#76558F`, `accentSoft`, `accentDark` | Marka rengi, kurucu kararı 2026-11-08 |
| Yüzey | `bgInset`, `line`, `glassHighlight`, `glassShadow`, `auroraBlue`, `auroraLilac` | Aurora Glass stili |
| Yazı | `inkPrimary`, `inkSecondary`, `inkTertiary` | `text-muted` yukarıda |
| Alan noktaları | `domainHealth`, `domainFinance`, `domainEducation`, `domainLife`, `domainVehicle` | Alan paleti, marka-özel |
| Seri/gradyan | `chartSeries`, `primaryGradient` | Türetilmiş listeler |

## 5. Kapsam dışı

- `breakpoint.*`: sözleşme yalnız web ürünleri için; Flutter'da uygulanmaz.
- `a11y.*`: `tokens.dart` yorumunda AA 4.5:1 notu var; token olarak üye yok.
- Tipografi (`LifeType`): bu bilet kapsamında değil.
- Koyu eşleme `semantic_colors.dart`: bu belgede ele alınmadı.

## 6. Açık kararlar (kod değişikliği gerektirenler; bu bilette yapılmadı)

1. `space.5` değeri: 22 mi 24 mü.
2. `radius.md` (16) için LifeOS karşılığı ve `radiusInput` (14) hizası.
3. `motion.slow` ve `motion.ease.soft` için LifeOS karşılığı.
4. `color.role.info` ve `color.role.focus` rolleri LifeOS'ta tanımsız.
