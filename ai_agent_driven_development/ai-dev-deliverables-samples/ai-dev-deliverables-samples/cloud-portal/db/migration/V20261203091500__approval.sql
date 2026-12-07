-- 산출물 D10(DB 설계서) — 정본이 엑셀 테이블 정의서에서 마이그레이션 파일로 이동.
-- 테이블/컬럼 설명은 COMMENT ON 으로 DB 자체에 남기고, 정의서가 필요하면 카탈로그에서 생성한다.
-- 규칙: .claude/rules/migrations.md

CREATE TABLE approval (
    id              uuid        PRIMARY KEY,
    tenant_id       uuid        NOT NULL,
    request_id      uuid        NOT NULL,
    requester_id    uuid        NOT NULL,
    approver_id     uuid,
    status          varchar(16) NOT NULL DEFAULT 'PENDING',
    amount_krw      bigint      NOT NULL,
    level           smallint    NOT NULL DEFAULT 1,
    reject_reason   varchar(500),
    decided_at      timestamptz,
    expires_at      timestamptz NOT NULL,
    created_at      timestamptz NOT NULL DEFAULT now(),
    updated_at      timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT ck_approval_status
        CHECK (status IN ('PENDING', 'APPROVED', 'REJECTED', 'EXPIRED')),
    CONSTRAINT ck_approval_self
        CHECK (approver_id IS NULL OR approver_id <> requester_id),
    CONSTRAINT ck_approval_reject_reason
        CHECK (status <> 'REJECTED' OR char_length(reject_reason) >= 5),
    CONSTRAINT uq_approval_request_level UNIQUE (tenant_id, request_id, level)
);

CREATE INDEX ix_approval_tenant_status ON approval (tenant_id, status, created_at DESC);

COMMENT ON TABLE  approval               IS '프로비저닝 요청에 대한 승인 단계. 고액 요청은 level 2까지 생성(AC-5)';
COMMENT ON COLUMN approval.tenant_id     IS '테넌트 경계. 모든 조회 조건에 포함';
COMMENT ON COLUMN approval.request_id    IS 'provisioning_request.id';
COMMENT ON COLUMN approval.requester_id  IS '요청자 사용자 ID. approver_id와 같을 수 없음(AC-4)';
COMMENT ON COLUMN approval.approver_id   IS '결정한 승인자. PENDING이면 NULL';
COMMENT ON COLUMN approval.status        IS 'PENDING→APPROVED|REJECTED|EXPIRED, 역방향 전이 없음';
COMMENT ON COLUMN approval.amount_krw    IS '요청 시점 예상 월비용(원). 임계값 비교 기준';
COMMENT ON COLUMN approval.level         IS '승인 단계(1=팀장, 2=비용 책임자)';
COMMENT ON COLUMN approval.reject_reason IS '반려 사유, 5자 이상(AC-3)';
COMMENT ON COLUMN approval.expires_at    IS '이 시각까지 결정 없으면 EXPIRED(AC-6)';
