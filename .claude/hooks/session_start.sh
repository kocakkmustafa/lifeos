#!/bin/bash
# LifeOS — Oturum Başlangıç Hook'u
# Her Claude Code oturumunda otomatik çalışır

echo ""
echo "╔══════════════════════════════════════════╗"
echo "║   LifeOS — Oturum Başlatılıyor           ║"
echo "╚══════════════════════════════════════════╝"
echo ""

# Mevcut durumu göster
if [ -f "PROGRESS.md" ]; then
  echo "📊 Mevcut ilerleme:"
  head -20 PROGRESS.md
  echo ""
fi

# Sıradaki görevi göster
if [ -f "TASKS_ALL.md" ]; then
  NEXT=$(grep -n "^\- \[ \]" TASKS_ALL.md | head -1)
  if [ -n "$NEXT" ]; then
    echo "📋 Sıradaki görev:"
    echo "   $NEXT"
  else
    echo "✅ Tüm görevler tamamlandı!"
  fi
  echo ""
  
  TOTAL=$(grep -c "^\- \[" TASKS_ALL.md 2>/dev/null || echo "0")
  DONE=$(grep -c "^\- \[x\]" TASKS_ALL.md 2>/dev/null || echo "0")
  echo "📈 İlerleme: $DONE / $TOTAL görev tamamlandı"
fi

# Güvenlik kontrolü
echo ""
echo "🔐 Güvenlik kontrolü:"
if [ -f "lib/" ]; then
  SECRETS=$(grep -r "api_key\|apiKey\|secret\|password" lib/ --include="*.dart" 2>/dev/null | grep -v "//\|secure\|envied\|kDebugMode" | wc -l)
  HTTP=$(grep -r "http://" lib/ --include="*.dart" 2>/dev/null | grep -v "https://" | wc -l)
  PRINTS=$(grep -r "print(" lib/ --include="*.dart" 2>/dev/null | grep -v "kDebugMode\|debugPrint\|//" | wc -l)
  
  [ "$SECRETS" -gt 0 ] && echo "   ⚠️  $SECRETS potansiyel hardcoded secret" || echo "   ✅ Secret taraması temiz"
  [ "$HTTP" -gt 0 ] && echo "   ⚠️  $HTTP HTTP bağlantısı (HTTPS olmalı)" || echo "   ✅ Tüm bağlantılar HTTPS"
  [ "$PRINTS" -gt 0 ] && echo "   ⚠️  $PRINTS korumasız print()" || echo "   ✅ Tüm loglar kDebugMode ile korumalı"
else
  echo "   ℹ️  lib/ klasörü henüz yok (proje oluşturulacak)"
fi

# Bloke görevler
if [ -f "BLOCKED.md" ]; then
  BLOCKED=$(grep -c "^\-" BLOCKED.md 2>/dev/null || echo "0")
  [ "$BLOCKED" -gt 0 ] && echo "" && echo "🚫 $BLOCKED bloke görev var — BLOCKED.md'yi kontrol et"
fi

echo ""
echo "📖 Talimatlar: CLAUDE.md | Görevler: TASKS_ALL.md"
echo "   Araştırma: research/RESEARCH.md + research/COMPETITOR_ANALYSIS.md"
echo ""
echo "▶ Devam etmek için: 'Sıradaki görevi uygula'"
echo ""
