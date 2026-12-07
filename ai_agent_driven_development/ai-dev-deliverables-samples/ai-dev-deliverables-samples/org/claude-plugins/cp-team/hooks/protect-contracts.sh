#!/usr/bin/env bash
# 산출물 A06 · PreToolUse Hook — 정본 파일 보호(fail-closed)
# 입력: stdin JSON {"tool_name": "...", "tool_input": {"file_path": "..."}}
# 종료 코드 2 = 도구 실행 차단(stderr 내용이 에이전트에게 전달됨)
set -uo pipefail

# jq가 없으면 판단할 수 없으므로 차단한다(fail-open 금지).
if ! command -v jq >/dev/null 2>&1; then
  echo "BLOCKED: jq가 없어 보호 규칙을 확인할 수 없습니다. 관리자에게 jq 설치를 요청하세요." >&2
  exit 2
fi

input="$(cat)"
path="$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty' 2>/dev/null)" || {
  echo "BLOCKED: Hook 입력을 해석할 수 없습니다." >&2
  exit 2
}

# 경로가 없으면(다른 도구) 통과
[ -z "$path" ] && exit 0

root="${CLAUDE_PROJECT_DIR:-$(pwd)}"
rel="${path#"$root"/}"

case "$rel" in
  contracts/*)
    echo "BLOCKED: contracts/ 는 정본입니다. 계약 변경은 사람이 PR로 제안하세요(ADR 필요)." >&2
    exit 2 ;;
  .github/workflows/*)
    echo "BLOCKED: CI 관문은 에이전트가 수정할 수 없습니다." >&2
    exit 2 ;;
  db/migration/V*.sql)
    # 새 마이그레이션 파일 생성은 허용, 이미 존재(=적용 가능성 있음)하는 파일 수정은 차단
    if [ -e "$root/$rel" ]; then
      echo "BLOCKED: 기존 마이그레이션($rel)은 수정 금지. 새 버전 파일을 추가하세요." >&2
      exit 2
    fi ;;
esac

exit 0
