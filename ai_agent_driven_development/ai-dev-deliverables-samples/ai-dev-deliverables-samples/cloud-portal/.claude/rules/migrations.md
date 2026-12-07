---
paths:
  - "db/migration/**"
  - "apps/portal-api/src/main/resources/db/**"
---

# 경로 규칙 — DB 마이그레이션

> 산출물 A03. 위 경로의 파일을 다룰 때만 컨텍스트에 로드된다.
> 기존 "DB 설계서(D10)"의 정본은 마이그레이션 파일 자체이며, 이 규칙이 그 작성 표준이다.

## 파일 이름
- `V<yyyyMMddHHmmss>__<snake_case_설명>.sql` (타임스탬프 버전 — 병렬 브랜치 충돌 방지)
- 하나의 파일 = 하나의 의도. 테이블 생성과 데이터 보정을 섞지 않는다.

## 반드시
- 모든 업무 테이블에 `tenant_id uuid not null` + 인덱스.
- `created_at`, `updated_at timestamptz not null default now()`.
- 테이블·컬럼 `COMMENT ON` 작성 — 이것이 DB 설계서의 "설명" 열을 대체한다.
- 상태 컬럼은 `CHECK` 제약으로 허용 값 명시.
- 대용량 테이블 인덱스는 `CREATE INDEX CONCURRENTLY` (별도 파일, 트랜잭션 밖).

## 금지
- 적용된 파일 수정(Hook이 차단). 고칠 것이 있으면 새 버전 추가.
- `DROP COLUMN` / `DROP TABLE` 을 기능 PR에 포함. 확장→전환→축소 3단계로 분리.
- 운영 데이터를 가정한 `UPDATE ... WHERE id = '<고정값>'`.

## 검증
- `./gradlew :apps:portal-api:test --tests '*MigrationTest'` (Testcontainers로 빈 DB에 전체 적용)
- PR 증거에 `flyway info` 출력 첨부.
