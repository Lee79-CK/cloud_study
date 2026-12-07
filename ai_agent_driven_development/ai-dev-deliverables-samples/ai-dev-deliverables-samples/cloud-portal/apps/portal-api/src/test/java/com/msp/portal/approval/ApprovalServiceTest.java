package com.msp.portal.approval;

// 산출물 D14(단위 테스트 케이스서·결과서) — 생략·대체.
// 테스트 케이스는 이 코드가 정본이고, 결과서는 CI 실행 결과(JUnit XML)가 대신한다.
// @DisplayName 의 "AC-n" 접두어로 요구사항 추적표(traceability.csv)가 자동 연결된다.

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;

class ApprovalServiceTest {

    private static final UUID TENANT = UUID.fromString("00000000-0000-0000-0000-0000000000a1");
    private static final UUID REQUESTER = UUID.randomUUID();
    private static final UUID APPROVER = UUID.randomUUID();
    private static final long THRESHOLD_KRW = 5_000_000L;

    private final Clock clock = Clock.fixed(Instant.parse("2026-12-03T00:00:00Z"), ZoneOffset.UTC);
    private InMemoryApprovalRepository repository;
    private RecordingAuditPublisher audit;
    private ApprovalService service;

    @BeforeEach
    void setUp() {
        repository = new InMemoryApprovalRepository();
        audit = new RecordingAuditPublisher();
        service = new ApprovalService(repository, audit, new ApprovalPolicy(THRESHOLD_KRW), clock);
    }

    @Nested
    class 승인 {

        @Test
        @DisplayName("AC-2: 승인자는 PENDING 요청을 승인하고 감사 이벤트가 남는다")
        void approve_pending() {
            var approval = service.open(TENANT, UUID.randomUUID(), REQUESTER, 1_000_000L);

            service.approve(TENANT, approval.id(), APPROVER);

            assertThat(repository.find(TENANT, approval.id()).status()).isEqualTo(ApprovalStatus.APPROVED);
            assertThat(audit.events()).singleElement()
                .satisfies(e -> {
                    assertThat(e.action()).isEqualTo("APPROVAL_APPROVED");
                    assertThat(e.before()).isEqualTo("PENDING");
                    assertThat(e.after()).isEqualTo("APPROVED");
                    assertThat(e.actorId()).isEqualTo(APPROVER);
                });
        }

        @Test
        @DisplayName("AC-4: 요청자는 자기 요청을 승인할 수 없다")
        void self_approval_is_rejected() {
            var approval = service.open(TENANT, UUID.randomUUID(), REQUESTER, 1_000_000L);

            assertThatThrownBy(() -> service.approve(TENANT, approval.id(), REQUESTER))
                .isInstanceOf(SelfApprovalNotAllowedException.class);
            assertThat(repository.find(TENANT, approval.id()).status()).isEqualTo(ApprovalStatus.PENDING);
            assertThat(audit.events()).isEmpty();
        }

        @Test
        @DisplayName("AC-5: 임계값 이상 금액은 1차 승인 후 2차 승인 단계가 생성된다")
        void high_amount_requires_second_level() {
            var requestId = UUID.randomUUID();
            var first = service.open(TENANT, requestId, REQUESTER, THRESHOLD_KRW);

            service.approve(TENANT, first.id(), APPROVER);

            assertThat(repository.findByRequest(TENANT, requestId))
                .extracting(Approval::level, Approval::status)
                .containsExactly(
                    org.assertj.core.groups.Tuple.tuple((short) 1, ApprovalStatus.APPROVED),
                    org.assertj.core.groups.Tuple.tuple((short) 2, ApprovalStatus.PENDING));
        }
    }

    @Nested
    class 반려_만료 {

        @Test
        @DisplayName("AC-3: 반려 사유가 5자 미만이면 거부된다")
        void reject_requires_reason() {
            var approval = service.open(TENANT, UUID.randomUUID(), REQUESTER, 1_000_000L);

            assertThatThrownBy(() -> service.reject(TENANT, approval.id(), APPROVER, "안됨"))
                .isInstanceOf(InvalidRejectReasonException.class);
        }

        @Test
        @DisplayName("AC-6: 만료 시각이 지난 PENDING 요청은 EXPIRED 로 전이된다")
        void expire_overdue() {
            var approval = service.open(TENANT, UUID.randomUUID(), REQUESTER, 1_000_000L);
            var later = Clock.offset(clock, java.time.Duration.ofHours(73));

            int expired = service.withClock(later).expireOverdue();

            assertThat(expired).isEqualTo(1);
            assertThat(repository.find(TENANT, approval.id()).status()).isEqualTo(ApprovalStatus.EXPIRED);
        }

        @Test
        @DisplayName("AC-7: 다른 테넌트의 승인 건은 존재하지 않는 것처럼 처리된다")
        void tenant_isolation() {
            var approval = service.open(TENANT, UUID.randomUUID(), REQUESTER, 1_000_000L);
            var otherTenant = UUID.randomUUID();

            assertThatThrownBy(() -> service.approve(otherTenant, approval.id(), APPROVER))
                .isInstanceOf(ApprovalNotFoundException.class);
        }
    }
}
