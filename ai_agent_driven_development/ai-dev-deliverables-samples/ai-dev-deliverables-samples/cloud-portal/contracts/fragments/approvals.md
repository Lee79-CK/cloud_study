# HTML 조각 계약 — 승인 대기 목록 (`approvals`)

> 산출물 D07(화면 정의서)의 **축소·대체** 형태.
> 픽셀 단위 레이아웃 대신 "서버가 돌려줄 HTML 조각의 구조와 상호작용"만 약속한다.
> 디자인은 디자인 시스템 컴포넌트를 따르며, 이 계약의 요소는 테스트 단언으로 그대로 옮겨진다.

| 항목 | 값 |
|---|---|
| 화면 ID | SCR-APV-01 |
| 관련 AC | 004 AC-1, AC-2, AC-5 |
| 엔드포인트 | `GET /approvals?status=PENDING&page={n}` |
| 조각 루트 | `<section id="approval-list">` |
| 교체 방식 | `hx-target="#approval-list"`, `hx-swap="outerHTML"` |
| 권한 | `ROLE_APPROVER` (없으면 403 조각) |

## 1. 구조 (필수 요소)
```html
<section id="approval-list" aria-busy="false">
  <table>
    <caption>승인 대기 요청</caption>
    <thead>…요청번호 | 요청자 | 자원 | 예상 월비용 | 요청일 | 동작…</thead>
    <tbody>
      <tr data-request-id="{uuid}" data-amount-krw="{정수}">
        …
        <td>
          <button hx-post="/approvals/{id}/approve" hx-confirm="승인하시겠습니까?">승인</button>
          <button hx-get="/approvals/{id}/reject-form" hx-target="#dialog">반려</button>
        </td>
      </tr>
    </tbody>
  </table>
  <nav class="pager" hx-boost="true">…</nav>
</section>
```

## 2. 상태별 응답
| 상태 | 조건 | 필수 요소 |
|---|---|---|
| 정상 | 1건 이상 | `tbody tr[data-request-id]` |
| 빈 상태 | 0건 | `.empty-state` 문구 "승인 대기 중인 요청이 없습니다." |
| 자기 요청 | 요청자 = 로그인 사용자 | 해당 행의 승인 버튼 `disabled` + `title="본인 요청은 승인할 수 없습니다"` (AC-4) |
| 고액 | `amount ≥ threshold` | 행에 `.badge-high` + 2차 승인 필요 표시 (AC-5) |
| 오류 | 서버 오류 | `<div role="alert" class="error">` + 재시도 버튼 |

## 3. 상호작용
- 승인 성공 → 해당 행 제거(`hx-swap="delete"`), 상단 토스트 `#toast` 갱신(OOB swap).
- 반려 → `#dialog`에 사유 입력 폼(사유 5자 이상 필수, AC-3).
- 30초마다 목록 갱신: `hx-trigger="every 30s"` (탭이 보이지 않으면 중지).

## 4. 계약 밖(구현 자유)
색상, 간격, 아이콘, 열 너비, 반응형 배치.
