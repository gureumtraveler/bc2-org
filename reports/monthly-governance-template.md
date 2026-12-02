# 월간 거버넌스 보고서 — <YYYY-MM>

작성: <작성자> · 기준일: <YYYY-MM-DD> · 대상: 조직 <조직 이름>

## 1. 계정과 드리프트

| 계정 | OU | 상태 | Control Tower 등록 | 드리프트 |
|---|---|---|---|---|
| <account> | <OU> | ACTIVE | 등록됨 | 없음 |

출처: Organizations, Control Tower 대시보드, `terraform plan`(No changes 여부)

## 2. 통제 준수

| 통제 | 대상 | 비준수 리소스 수 | 조치 |
|---|---|---|---|
| AWS-GR_S3_BUCKET_PUBLIC_READ_PROHIBITED | Workloads OU | <n> | <조치> |

출처: Control Tower 활성화된 제어, AWS Config 규칙 평가

## 3. 정책 변경 이력

| 날짜 | PR | 변경 | 승인자 |
|---|---|---|---|
| <date> | #<n> | <요약> | <approver> |

출처: GitHub PR, production 환경 배포 기록

## 4. 고객별 비용과 예산

| 비용 범주 값 | 이번 달 비용(USD) | 예산(USD) | 사용률 |
|---|---|---|---|
| customer-a | <n> | 10 | <n>% |
| platform | <n> | 5 | <n>% |
| shared-security | <n> | - | - |

출처: Cost Explorer(비용 범주 `bc2-team`로 그룹), Budgets, Data Exports(FOCUS) Athena 쿼리

## 5. 비용 이상과 최적화 권고

| 구분 | 내용 | 영향(USD) | 조치 |
|---|---|---|---|
| 이상 탐지 | <서비스> | <n> | <조치> |
| 최적화 권고 | <권고> | <절감액> | <조치> |

출처: Cost Anomaly Detection, Cost Optimization Hub
