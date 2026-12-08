#!/bin/sh
# 연말정산 계산기 GitHub Pages 배포 — 저장소(superming7890-max.github.io)가 생긴 뒤 실행
set -eu
REPO="superming7890-max/superming7890-max.github.io"
SITE="https://superming7890-max.github.io"
cd "$(dirname "$0")"

if ! gh api "repos/$REPO" >/dev/null 2>&1; then
  echo "ERR: 저장소 $REPO 가 없습니다. 사용자가 https://github.com/new 에서 정확히 superming7890-max.github.io 이름으로 Public 저장소를 만들어야 합니다."
  exit 1
fi

git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/$REPO.git"
git push -u origin main

echo "--- Pages 상태"
gh api "repos/$REPO/pages" 2>&1 | head -20 || true

i=0
while [ "$i" -lt 60 ]; do
  code=$(curl -s -o /dev/null -w '%{http_code}' "$SITE/tax-calc/")
  echo "[$i] $SITE/tax-calc/ -> $code"
  [ "$code" = "200" ] && break
  i=$((i+1))
  sleep 5
done
curl -sI "$SITE/tax-calc/" | head -20
