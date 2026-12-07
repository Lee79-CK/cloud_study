---
name: cp-htmx-screen
description: cloud-portal에 새 HTMX 화면(목록·상세·폼)을 추가할 때 사용. 조각 계약 작성 → 컨트롤러 테스트 → 템플릿 → 접근성 점검 순서를 강제한다.
---

# cp-htmx-screen — 화면 추가 절차

> 산출물 A04(팀 Skill). 기존 "화면 정의서(D07)"를 쓰던 자리를 이 절차 + HTML 조각 계약이 대신한다.

## 입력으로 확인할 것
- 스펙의 화면 관련 AC 번호 (예: `docs/specs/004-approval/spec.md` AC-1, AC-2)
- 조각 계약 파일이 있는가: `contracts/fragments/<화면>.md`
  - 없으면 **멈추고** 사람에게 계약 초안 작성을 요청한다(계약은 에이전트가 쓰지 않음).

## 절차
1. **계약 읽기** — 조각의 `id`, `hx-target`, `hx-swap`, 필수 `data-*` 속성, 빈 상태/오류 상태를 목록화한다.
2. **빨간 테스트** — `MockMvc`로 조각 응답을 요청하고 계약의 필수 요소를 단언하는 테스트를 먼저 작성·커밋한다.
   - 단언 예: `#approval-list tbody tr[data-request-id]` 존재, 빈 목록 시 `.empty-state` 문구.
3. **컨트롤러** — `HX-Request` 헤더가 있으면 조각만, 없으면 전체 레이아웃을 반환.
4. **템플릿** — `templates/fragments/<화면>.html`. 인라인 스크립트 금지. 상호작용이 크면 React 아일랜드(`data-island="..."`)로 분리.
5. **접근성** — 버튼에 텍스트 또는 `aria-label`, 표에 `<caption>`, 폼 필드에 `<label for>`.
6. **증거** — 테스트 결과와 화면 스크린샷(빈/정상/오류 3상태)을 PR 증거 묶음에 첨부.

## 완료 기준
- 계약에 적힌 모든 요소에 대한 단언이 존재하고 통과
- 3상태 스크린샷
- 새 JS 의존성 없음(있으면 계획 단계에서 승인 기록)
