# 004 승인 워크플로 — 구현 계획

> 산출물 D11(프로그램 상세 설계서) — **생략·대체**의 일부. 에이전트가 spec.md로부터 초안을 쓰고,
> 스쿼드 경력이 검토·승인한 뒤에만 태스크를 시작한다(관문 G3: 계획 승인).
> 상세 로직은 코드와 테스트가 정본이며, 이 문서는 "방향과 경계"만 담는다.

승인: 프로비저닝-경력 (2026-11-28) · 보안 검토: 보안 담당 (2026-11-28, 정식 가중치)

## 1. 모듈과 경계
- `approval` 모듈 신설(Spring Modulith). 공개 API: `ApprovalService`, 이벤트 `ApprovalDecided`.
- `provisioning` 모듈은 `ApprovalDecided(APPROVED, 최종 단계)` 이벤트를 받아 어댑터 작업 생성.
- `audit` 모듈은 모든 `Approval*` 이벤트를 구독해 기록(ADR-0005).

## 2. 데이터
- 테이블 `approval` 1개, 단계별 1행(level 1, 2). 마이그레이션 `V20261203091500__approval.sql`.
- 자기 승인 금지·반려 사유 길이는 DB CHECK로 이중 방어.

## 3. 주요 흐름
```mermaid
sequenceDiagram
  participant U as 승인자
  participant W as portal-web(HTMX)
  participant A as ApprovalService
  participant P as provisioning
  participant D as adapter
  U->>W: 승인 클릭
  W->>A: POST /approvals/{id}/approve
  A->>A: 테넌트·자기승인·상태 검증
  alt 금액 ≥ 임계값 && level=1
    A->>A: level 2 PENDING 생성
  else 최종 승인
    A-->>P: ApprovalDecided(APPROVED)
    P->>D: POST provision-jobs (Idempotency-Key)
  end
  A-->>W: 행 제거 조각 + 토스트(OOB)
```

## 4. 결정이 필요했던 것
| 항목 | 선택 | 이유 |
|---|---|---|
| 이벤트 발행 | 트랜잭션 아웃박스(Modulith 이벤트 레지스트리) | 승인 커밋과 작업 생성의 원자성 |
| 만료 처리 | 5분 주기 배치 | 정확한 시각 필요 없음, 단순성 |
| 임계값 | 설정값 `approval.policy.threshold-krw` | 고객사별 상이 |

## 5. 위험
- 동시 승인(두 승인자가 동시에 클릭) → `UPDATE ... WHERE status='PENDING'` 조건부 갱신, 영향 행 0이면 409.
- 이벤트 유실 → 아웃박스 미완료 이벤트 재발행 + 알람(E7 연계).

## 6. 변경 건 분할
C1 테이블·엔티티 → C2 서비스·이벤트 → (C3 화면 | C4 2차 승인 | C5 만료 배치) 병렬
