# 고객 계정 온보딩 런북

대상: 새 고객 계정 1개를 Workloads OU에 추가할 때. 실행자: 플랫폼 운영자(관리 계정 권한).

## 체크리스트

| # | 단계 | 어디서 | 확인 기준 |
|---|---|---|---|
| 1 | Account Factory로 계정 생성 (`<customer>` 이름, Workloads OU) | Control Tower 콘솔 | 계정 팩토리 상태 "등록됨", Organizations ACTIVE |
| 2 | 가드레일 상속 확인 | Control Tower > 조직 > 계정 | OU의 통제·SCP가 계정에 표시됨 |
| 3 | 고객 그룹과 할당 추가 | 이 저장소 PR (`org/identity-center.tf`, `org/assignments.tf`) | PR plan: 그룹 1, 할당 1 추가 → 승인 → apply |
| 4 | 비용 범주에 고객 값 추가 | Billing > Cost Categories (`bc2-team`) | 규칙에 고객 계정 → `<customer>` |
| 5 | 고객 예산 생성 | Budgets | 월 한도, 80% 실제 비용 알림, 수신자 주소 확인 완료 |
| 6 | 태그 규칙 안내 | 고객 담당자 | `Project=bootcamp2-cust` 외 값은 태그 정책이 생성 시 거부 |
| 7 | 월간 보고서 대상에 추가 | `reports/monthly-governance-template.md` | 고객 행 추가 |

## 되돌리기

- 할당·그룹: PR로 코드에서 지우고 apply.
- 계정: Account Factory에서 관리 해제 → Suspended OU로 이동 → 계정 해지(해지 후 90일 사후 기간).
- 비용 범주·예산: 콘솔에서 고객 값과 예산 삭제.

## 주의

- 계정 ID는 커밋하지 않는다. 코드는 계정 이름으로 ID를 조회한다.
- 파이프라인 로그는 공개 저장소에서 누구나 본다. 조직 계정 ID는 실행 시 마스킹된다.
