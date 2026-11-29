#!/usr/bin/env bash
# 피클볼 가이드 → GitHub Pages 배포 (저장소가 생긴 뒤 실행)
# 사용: bash work/gh-deploy/deploy.sh  [push 이후 Pages 빌드 상태까지 확인]
set -euo pipefail
cd "$(dirname "$0")"

REPO="jinsangman-hue/pickleball-guide"
URL="https://jinsangman-hue.github.io/pickleball-guide/"

git init -b main >/dev/null 2>&1 || true
git config core.autocrlf false
git config user.name "jinsangman-hue"
git config user.email "jinsangman-hue@users.noreply.github.com"
git add -A
git commit -m "피클볼 초보→중급 필수 전략 7가지 웹페이지" >/dev/null 2>&1 || echo "(변경 없음: 이미 커밋됨)"

git remote remove origin >/dev/null 2>&1 || true
git remote add origin "https://github.com/${REPO}.git"
git push -u origin main

echo "--- push 완료: ${REPO} ---"
gh api "repos/${REPO}" --jq '{name, visibility: .visibility, default_branch, homepage}' || true

echo "--- actions runs ---"
gh run list -R "$REPO" --limit 5 || true

echo "--- pages ---"
gh api "repos/${REPO}/pages" --jq '{status, cname, html_url: .html_url, url: .url}' 2>&1 || echo "(Pages 아직 꺼짐 — 워크플로가 켭니다)"

echo "--- 접속 확인 ---"
for i in $(seq 1 20); do
  code=$(curl -s -o /dev/null -w '%{http_code}' "$URL" || true)
  echo "[$i] $URL → HTTP $code"
  [ "$code" = "200" ] && break
  sleep 15
done
