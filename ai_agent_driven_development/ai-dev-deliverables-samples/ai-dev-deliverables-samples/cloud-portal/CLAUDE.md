# CLAUDE.md — cloud-portal (루트)

> 산출물 A02 · 기존 "코딩 표준서(D13)"의 정본을 대체하는 에이전트용 작업 지침.
> 사람이 읽어도 되는 수준으로 짧게 유지한다(200줄 이하). 세부 규칙은 `.claude/rules/`로 분리.

## 프로젝트 한 줄
고객사 클라우드 자원을 신청·승인·프로비저닝·모니터링하는 MSP 셀프서비스 포털.

## 구조
- `apps/portal-web` — HTMX 4 화면 + React 19.2 아일랜드(Vite 8). 화면은 서버가 HTML 조각을 반환한다.
- `apps/portal-api` — Spring Boot 4(Modulith 2). 모듈: `tenant`, `audit`, `provisioning`, `approval`, `inventory`.
- `apps/adapter` — FastAPI + Pydantic 2. 클라우드 API 호출 전담. `uv`로 의존성 관리.
- `contracts/` — OpenAPI·HTML 조각 계약. **정본**이다. 수정은 사람만(Hook으로 차단).
- `db/migration/` — Flyway 마이그레이션. 적용된 파일은 절대 수정하지 않는다.

## 명령
- API 테스트: `./gradlew :apps:portal-api:test`
- 어댑터 테스트: `cd apps/adapter && uv run pytest -q`
- 계약 호환성: `oasdiff breaking contracts/base.openapi.yaml contracts/cloud-adapter.openapi.yaml --fail-on ERR`
- 금지 패턴: `scripts/ci/forbidden-patterns.sh`

## 작업 방식(반드시)
1. 하나의 세션 = 하나의 태스크(`docs/specs/*/tasks.md`의 T 번호). 범위를 넘으면 멈추고 보고한다.
2. **빨간 커밋 먼저**: 실패하는 테스트를 먼저 커밋하고, 그 다음 구현한다.
3. 기존 테스트의 단언을 약화·삭제하지 않는다. 필요하면 이유를 적고 사람에게 묻는다.
4. 새 의존성 추가, 스키마 변경, 권한·인증 코드 변경은 계획 단계에서 사람 승인을 받는다.
5. 완료 보고에는 실행한 명령과 결과(통과 수/실패 수)를 그대로 붙인다. "통과했을 것"은 금지.

## 도메인 규칙
- 용어는 `docs/domain/glossary.md`를 따른다. "요청(Request)"과 "주문(Order)"을 섞지 않는다.
- 모든 상태 변경은 `audit` 모듈 이벤트를 발행한다(누가·언제·무엇을·이전→이후).
- 테넌트 경계: 모든 조회 쿼리는 `tenant_id` 조건을 가진다. 예외 없음.
- 외부 클라우드 계정 접근은 AssumeRole + ExternalId. 장기 키를 코드·설정에 두지 않는다.

## 하지 말 것
- `contracts/**`, `db/migration/V*`(기존 파일), `.github/workflows/**` 수정
- 테스트를 `@Disabled`/`skip` 처리해서 통과시키기
- 로그에 토큰·키·고객 식별정보 출력

## 더 보기
- 리뷰 기준: `REVIEW.md` · 마이그레이션 규칙: `.claude/rules/migrations.md`
- 화면 만들기: `/cp-htmx-screen` Skill · 위협 모델: `docs/security/threat-model.md`
