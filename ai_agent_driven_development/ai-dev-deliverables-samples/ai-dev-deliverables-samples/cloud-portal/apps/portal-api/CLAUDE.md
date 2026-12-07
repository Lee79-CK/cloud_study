# CLAUDE.md — apps/portal-api (하위 지침)

> 산출물 A02(계층형). 이 디렉터리에서 작업할 때 루트 CLAUDE.md에 **추가로** 적용된다.

## 스택 메모
- Spring Boot 4 / Jackson 3 / Spring Modulith 2.
- 테스트에서 빈 대체는 `@MockitoBean`(구 `@MockBean` 사용 금지).
- 외부 HTTP 호출은 `@ImportHttpServices` 기반 선언형 클라이언트만 사용.
- 통합 테스트 DB는 Testcontainers PostgreSQL. H2 금지.

## 모듈 경계
- 다른 모듈의 `internal` 패키지를 import하지 않는다. 모듈 간 통신은 이벤트 또는 공개 API.
- `ApplicationModules.of(PortalApplication.class).verify()` 테스트가 깨지면 구현을 고치지, 테스트를 고치지 않는다.

## 승인(approval) 모듈
- 상태: `PENDING → APPROVED | REJECTED | EXPIRED`. 역방향 전이 없음.
- 승인자 = 요청자인 경우 거부(자기 승인 금지, AC-4).
- 금액 임계값은 `approval.policy.threshold-krw` 설정값. 코드 상수 금지.

## 테스트 이름
- `@DisplayName("AC-<번호>: <기대 동작>")` 형식. 추적표(traceability.csv)가 이 이름으로 자동 연결된다.
