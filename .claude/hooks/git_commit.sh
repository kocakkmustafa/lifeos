#!/bin/bash
# .claude/hooks/git_commit.sh
# Görev tamamlandığında manuel çağrılır (Claude Code tarafından).
# Kullanım: bash .claude/hooks/git_commit.sh "V1-012" "Today domain katmanı oluşturuldu"

TASK_ID="$1"
MESSAGE="$2"

if [ -z "$TASK_ID" ] || [ -z "$MESSAGE" ]; then
  echo "Kullanım: git_commit.sh <TASK_ID> <mesaj>"
  exit 1
fi

# Versiyon prefix
VERSION=$(echo "$TASK_ID" | grep -oE "V[0-9]")

# Stage all
git add -A

# Commit
git commit -m "feat($TASK_ID): $MESSAGE" \
  -m "LifeOS $VERSION aşaması" \
  -m "Görev: $TASK_ID tamamlandı"

if [ $? -eq 0 ]; then
  echo "✅ Commit başarılı: feat($TASK_ID): $MESSAGE"
  
  # Push
  git push origin "$(git branch --show-current)" 2>/dev/null
  if [ $? -eq 0 ]; then
    echo "✅ GitHub'a push edildi"
  else
    echo "⚠️  Push başarısız — internet bağlantısını veya remote'u kontrol et"
  fi
else
  echo "❌ Commit başarısız"
  exit 1
fi
