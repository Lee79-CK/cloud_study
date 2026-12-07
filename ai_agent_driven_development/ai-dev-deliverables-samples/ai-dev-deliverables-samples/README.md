# AI Agent 기반 개발 방법론 — 산출물 변화 목록과 샘플

일반적인 개발 산출물(D01~D23)이 AI Agent 기반 방법론을 적용하면 어떻게 **유지·변경·축소·생략(대체)** 되는지,
그리고 무엇이 **새로 추가(A01~A16)** 되는지를 정리하고, 각 항목의 샘플 파일을 실제 저장소 형태로 담았습니다.

- 전체 목록(필터·정렬 가능): `00_산출물_목록.xlsx` — 요약 / 산출물 목록 / 단계별 / 범례 시트
- 샘플 프로젝트: `cloud-portal/` — MSP 셀프서비스 포털의 「004 승인 워크플로」 기능 하나를 관통하는 예시
- 조직 배포물: `org/` — 관리형 설정, 사내 플러그인 마켓플레이스

> **'생략'은 "안 만든다"가 아니라 "다른 산출물이 정본이 된다"는 뜻입니다.**
> 공공·SI·감리 대상 사업은 계약상 문서 제출이 필요할 수 있으므로, 정본(저장소)에서 제출본을 자동 생성하고
> 대체 범위를 착수 시 발주처와 합의하세요(예: `cloud-portal/docs/plan/project-plan-ai-section.md` 7.4절).

---

## 1. 한눈에 보기 (39개)

| 구분 | 건수 | 산출물 |
|---|---|---|
| 유지 | 6 | 용어 사전(강화), 아키텍처 정의서(+ADR), 소스코드, 보안 점검 결과서(+위협 모델), 이행·배포 계획서, 매뉴얼 |
| 변경 | 10 | 수행계획서, WBS, 요구사항 정의서, 요구사항 추적표, 인터페이스 정의서, DB 설계서, 코딩 표준서, 코드 리뷰 체크리스트, 테스트 결과 보고서, 장애 보고서 |
| 축소 | 5 | 유스케이스 명세서, 화면 정의서, 통합 테스트 시나리오·결과서, 주간·월간 보고, 회의록 |
| 생략·대체 | 2 | 프로그램 상세 설계서 → plan.md + tasks.md · 단위 테스트 케이스서·결과서 → 테스트 코드 + CI |
| 신규 | 16 | AI 사용 원칙, CLAUDE.md 계층, 경로 규칙, 팀 Skill, 서브에이전트, 권한·Hook·샌드박스, MCP 허용 목록, 플러그인, 관리형 설정, 세션 기록표, PR 증거 묶음, REVIEW.md, CI 관문, 하네스 회의록, AI 지표·비용, 버그 기록 |

## 2. 기존 산출물의 변화

| ID | 산출물 | 구분 | 바뀌는 점 | 샘플 |
|---|---|---|---|---|
| D01 | 수행계획서 | 변경 | 「AI 활용 개발 계획」 장 추가(도구·데이터 경계·역할·산출물 대체) | `docs/plan/project-plan-ai-section.md` |
| D02 | WBS·일정 | 변경 | 에픽 → 변경 건(PR) → 태스크(AI 세션), 종속성 웨이브·임계 경로 | `docs/plan/epic-plan.md` |
| D03 | 요구사항 정의서 | 변경 | 기능별 spec.md(AC·열린 질문), 저장소 버전 관리 | `docs/specs/004-approval/spec.md` |
| D04 | 요구사항 추적표 | 변경 | AC ↔ 테스트 이름 ↔ CI 결과 자동 연결 | `docs/specs/traceability.csv` |
| D05 | 유스케이스 명세서 | 축소 | spec.md의 역할·AC로 흡수 | (spec.md) |
| D06 | 용어 사전 | 유지 | 코드 식별자 열 추가, 에이전트가 직접 참조 | `docs/domain/glossary.md` |
| D07 | 화면 정의서 | 축소 | HTML 조각 계약(구조·상태·상호작용)만 | `contracts/fragments/approvals.md` |
| D08 | 아키텍처 정의서 | 유지 | 개별 판단은 ADR로 분리 | `docs/adr/ADR-0005-approval-events.md` |
| D09 | 인터페이스 정의서 | 변경 | OpenAPI가 정본, oasdiff 호환성 관문 | `contracts/cloud-adapter.openapi.yaml` |
| D10 | DB 설계서 | 변경 | 마이그레이션 + COMMENT ON이 정본 | `db/migration/V20261203091500__approval.sql` |
| D11 | 프로그램 상세 설계서 | **생략·대체** | plan.md(방향·경계) + tasks.md(세션 완료 기준) | `docs/specs/004-approval/plan.md`, `tasks.md` |
| D12 | 소스코드 | 유지 | PR ≤400줄, 빨간 커밋 → 초록 커밋 | — |
| D13 | 코딩 표준서 | 변경 | CLAUDE.md + 경로 규칙 + 린터·Hook(기계 강제) | `CLAUDE.md` |
| D14 | 단위 테스트 케이스서·결과서 | **생략·대체** | 테스트 코드(@DisplayName=AC) + CI 리포트 | `apps/portal-api/src/test/.../ApprovalServiceTest.java` |
| D15 | 통합 테스트 시나리오·결과서 | 축소 | 주요 흐름만 문서, 실행·결과는 자동화 | — |
| D16 | 코드 리뷰 체크리스트 | 변경 | 사람은 증거·의도·경계·이해 가능성에 집중 | `docs/process/review-checklist.md` |
| D17 | 테스트 결과 보고서 | 변경 | PR마다 증거 묶음 | `.github/pull_request_template.md` |
| D18 | 보안 점검 결과서 | 유지 | + 위협 모델(AI 에이전트를 행위자로, 폭발 반경) | `docs/security/threat-model.md` |
| D19 | 이행·배포 계획서 | 유지 | 확장 → 전환 → 축소, 기능 플래그 | — |
| D20 | 매뉴얼 | 유지 | AI 초안 → 사람 검수 | — |
| D21 | 주간·월간 보고 | 축소 | 결과 지표 대시보드 + 해석 3줄 | `docs/governance/metrics.md` |
| D22 | 회의록 | 축소 | 결정·조치만, 하네스 회의는 별도 양식 | (A14) |
| D23 | 장애 보고서 | 변경 | 비난 없는 사후 검토 → 하네스 개선 조치 | `docs/incidents/_template.md` |

## 3. 새로 추가되는 산출물

| ID | 산출물 | 역할 | 샘플 |
|---|---|---|---|
| A01 | AI 사용 원칙 | 위임 수준·루프 가중치·데이터 경계·책임 | `docs/process/ai-stance.md` |
| A02 | CLAUDE.md 계층 | 에이전트 작업 지침(루트 + 디렉터리별) | `CLAUDE.md`, `apps/portal-api/CLAUDE.md` |
| A03 | 경로 규칙 | 특정 경로 작업 시에만 로드 | `.claude/rules/migrations.md` |
| A04 | 팀 Skill | 반복 절차 패키징 | `.claude/skills/cp-htmx-screen/SKILL.md` |
| A05 | 서브에이전트 | 분리된 컨텍스트의 읽기 전용 리뷰어 | `.claude/agents/cp-reviewer.md` |
| A06 | 권한·Hook·샌드박스 | deny→ask→allow, 정본 보호 Hook(fail-closed) | `.claude/settings.json`, `.claude/hooks/protect-contracts.sh` |
| A07 | MCP 허용 목록 | 서버별 범위·권한·검토 주기·거절 이력 | `docs/process/mcp-registry.md` |
| A08 | 플러그인·마켓플레이스 | 하네스를 버전 단위로 배포 | `org/claude-plugins/` |
| A09 | 관리형 설정 | 개인 설정보다 우선하는 조직 정책 | `org/managed-settings.json` |
| A10 | AI 세션 기록표 | 재작업 원인·하네스 개선 후보 수집 | `docs/process/session-log.md` |
| A11 | PR 증거 묶음 템플릿 | 명령·출력·스크린샷·AI 사용 기록 | `.github/pull_request_template.md` |
| A12 | REVIEW.md | AI·사람 공통 리뷰 기준(기본 브랜치 고정) | `REVIEW.md` |
| A13 | CI 관문 | 금지 패턴·테스트 보호·계약·테스트·AI 1차 리뷰 | `.github/workflows/ci.yml`, `scripts/ci/forbidden-patterns.sh` |
| A14 | 하네스 회의록 | 데이터 → 규칙·Skill·권한 개선 결정 | `docs/process/harness-review-2026-12-02.md` |
| A15 | AI 지표·비용 정의 | 결과 지표 vs 활동 지표, 비용 한도 | `docs/governance/metrics.md` |
| A16 | 버그 기록 | 재현→가설→검증→수정→하네스 반영 | `docs/bugs/2026-11-24-stuck-provisioning.md` |

(샘플 경로는 별도 표시가 없으면 `cloud-portal/` 기준)

## 4. 샘플을 읽는 순서 추천
1. `docs/process/ai-stance.md` — 팀 규칙의 출발점
2. `docs/plan/epic-plan.md` → `docs/specs/004-approval/spec.md` → `plan.md` → `tasks.md` — 요구에서 세션까지
3. `contracts/`, `db/migration/`, `ApprovalServiceTest.java` — 문서 대신 정본이 된 파일들
4. `CLAUDE.md`, `.claude/`, `REVIEW.md`, `.github/` — 에이전트를 통제하는 하네스
5. `docs/process/harness-review-*.md`, `docs/governance/metrics.md` — 하네스를 개선하는 운영 루프

## 5. 재사용 시 주의
- 샘플의 수치·이름·일정은 가상입니다. 팀 상황에 맞게 바꾸세요.
- `settings.json`, `managed-settings.json`, 플러그인 매니페스트의 키 이름과 지원 범위는 사용하는 Claude Code 버전의 공식 문서로 확인 후 적용하세요.
- `protect-contracts.sh`와 `forbidden-patterns.sh`는 실제로 실행 검증했습니다(Hook: jq 없음·잘못된 입력 시 차단 확인). `ci.yml`과 Java 테스트는 형식 예시이며 프로젝트 빌드 설정에 맞춰 조정이 필요합니다.
