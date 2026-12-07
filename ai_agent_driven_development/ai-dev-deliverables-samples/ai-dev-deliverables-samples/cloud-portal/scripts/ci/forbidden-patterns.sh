#!/usr/bin/env bash
# 산출물 A13 · 금지 패턴 검사 — PR에서 "추가된 줄"만 검사한다.
# 사용: BASE_REF=origin/main scripts/ci/forbidden-patterns.sh
set -euo pipefail

BASE_REF="${BASE_REF:-origin/main}"

# 패턴|설명  (확장 정규식)
RULES=(
  '@Disabled|테스트 비활성화(@Disabled)'
  'pytest\.mark\.skip|테스트 건너뛰기(pytest skip)'
  '\.skip\(|테스트 건너뛰기(.skip)'
  'AKIA[0-9A-Z]{16}|AWS 액세스 키 하드코딩'
  'System\.out\.println|System.out 로그'
  'printStackTrace\(\)|printStackTrace 사용'
  '--no-verify|훅 우회(--no-verify)'
  'TODO\(ai\)|에이전트가 남긴 미완료 표시'
  'verify=False|TLS 검증 비활성화'
)

added="$(git diff -U0 "$BASE_REF"...HEAD -- . ':(exclude)scripts/ci/forbidden-patterns.sh' ':(exclude)*.md' \
  | grep -E '^\+[^+]' || true)"

fail=0
for rule in "${RULES[@]}"; do
  pattern="${rule%%|*}"
  desc="${rule#*|}"
  hits="$(printf '%s\n' "$added" | grep -nE -- "$pattern" || true)"
  if [ -n "$hits" ]; then
    echo "✗ $desc"
    printf '%s\n' "$hits" | sed 's/^/    /' | head -5
    fail=1
  fi
done

if [ "$fail" -eq 1 ]; then
  echo "금지 패턴이 발견되었습니다. 예외가 필요하면 ADR 또는 리드 승인 후 규칙을 조정하세요."
  exit 1
fi
echo "✓ 금지 패턴 없음 (기준: $BASE_REF)"
