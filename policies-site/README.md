# lifeos-policies — Deploy Guide

Bu klasör, **LifeOS** uygulamasının App Store ve Google Play Store'a sunulması için zorunlu olan **gizlilik politikası, hizmet şartları ve destek** sayfalarını barındıran statik bir Jekyll site iskeletidir.

## Hedef URL'ler

App Store ve Google Play metadata'sında zaten kullanılan URL'ler şunlar:

| Sayfa | URL |
|-------|-----|
| Ana | `https://kocakkmustafa.github.io/lifeos-policies/` |
| Gizlilik | `https://kocakkmustafa.github.io/lifeos-policies/privacy.html` |
| Şartlar | `https://kocakkmustafa.github.io/lifeos-policies/terms.html` |
| Destek | `https://kocakkmustafa.github.io/lifeos-policies/support.html` |

## Deploy — Adım Adım

### 1) Yeni public repo oluştur

GitHub'da yeni bir public repo aç:

- **İsim:** `lifeos-policies`
- **Owner:** `kocakkmustafa`
- **Görünürlük:** Public
- **Şablon:** Boş

### 2) İçeriği yeni repoya kopyala

LifeOS repo kökünden:

```bash
# 1. Yeni repoyu local'e klonla
gh repo clone kocakkmustafa/lifeos-policies ~/Documents/lifeos-policies

# 2. Bu klasörün tüm içeriğini kopyala (README dahil)
cp -R policies-site/. ~/Documents/lifeos-policies/

# 3. İlk commit + push
cd ~/Documents/lifeos-policies
git add -A
git commit -m "Initial site: privacy, terms, support"
git push origin main
```

### 3) GitHub Pages'i etkinleştir

GitHub'da `lifeos-policies` repo → **Settings** → **Pages**:

- **Source:** Deploy from a branch
- **Branch:** `main` · `/ (root)`
- **Save**

1-2 dakika içinde site `https://kocakkmustafa.github.io/lifeos-policies/` adresinde yayınlanır.

### 4) URL'leri doğrula

Aşağıdaki dört URL HTTP 200 dönmeli:

```bash
curl -sI https://kocakkmustafa.github.io/lifeos-policies/ | head -1
curl -sI https://kocakkmustafa.github.io/lifeos-policies/privacy.html | head -1
curl -sI https://kocakkmustafa.github.io/lifeos-policies/terms.html | head -1
curl -sI https://kocakkmustafa.github.io/lifeos-policies/support.html | head -1
```

## Yerel Önizleme (opsiyonel)

```bash
cd ~/Documents/lifeos-policies
bundle init
bundle add jekyll
bundle exec jekyll serve --baseurl ""
# → http://127.0.0.1:4000
```

## İçerik Güncelleme Akışı

Privacy / Terms metni değişeceği zaman:

1. Hem LifeOS repo'sundaki `docs/privacy_policy.md` (kaynak metin)
2. Hem `lifeos-policies` repo'sundaki `privacy.md` (Jekyll front-matter ile)

güncellenmelidir. İkisi senkron tutulmalı. (İleride bu senkronizasyon otomatize edilebilir.)

## İçerik Yapısı

| Dosya | Amaç |
|-------|------|
| `_config.yml` | Jekyll site config (tema yok, kramdown markdown) |
| `_layouts/default.html` | Tüm sayfaların temel HTML iskeleti |
| `assets/style.css` | Kâğıt-hissiyatlı warm minimal CSS, light + dark mode |
| `index.md` | Landing sayfası, üç kart |
| `privacy.md` | Gizlilik Politikası |
| `terms.md` | Hizmet Şartları |
| `support.md` | Destek + SSS |

## Custom Domain (gelecekte)

Eğer ileride `policies.lifeos.app` gibi özel bir domain bağlamak istersen:

1. DNS sağlayıcıda `policies` alt-domain için `CNAME` → `kocakkmustafa.github.io`
2. `lifeos-policies/CNAME` dosyasına `policies.lifeos.app` yaz
3. GitHub Pages → **Custom domain** alanına gir
4. **Enforce HTTPS** kutusunu işaretle

LifeOS'un metadata URL'lerinde de güncelleme gerekir.

---

**Sürüm:** v1.0 — 29 Nisan 2026
**Sahip:** Mustafa Kaan Koçak (kocakmkaan@gmail.com)
