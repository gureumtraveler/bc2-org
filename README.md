# bc2-org

AWS BootCamp 2(실무 운영편) 실습 저장소. Organizations·Control Tower·Identity Center를 Terraform으로 관리한다.

- `bootstrap/` 상태 버킷(로컬 상태)
- `org/` 조직 코드(S3 백엔드, `use_lockfile`)
- `scripts/gen-imports.sh` 콘솔·CLI로 만든 리소스의 import 블록 생성

계정 ID는 `org/terraform.tfvars`(커밋하지 않음)에 둔다. `terraform.tfvars.example` 참고.

## CI/CD (B2-09)

`.github/workflows/terraform-org.yml`
- PR: `fmt -check` → `init` → `validate` → `plan`, 결과를 PR 코멘트로 남긴다. 역할 `bc2-gha-plan`(읽기 전용 + 상태 잠금 파일).
- main 병합: `production` 환경 승인 후 `apply`. 역할 `bc2-gha-apply`.
- 장기 액세스 키 없이 GitHub OIDC로 역할을 맡는다. 계정 ID는 저장소 변수(`MGMT_ACCOUNT_ID`, `AUDIT_ACCOUNT_ID`, `LOGARCHIVE_ACCOUNT_ID`, `WORKLOAD_DEV_ACCOUNT_ID`)로 넣는다.
