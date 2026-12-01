# bc2-org

AWS BootCamp 2(실무 운영편) 실습 저장소. Organizations·Control Tower·Identity Center를 Terraform으로 관리한다.

- `bootstrap/` 상태 버킷(로컬 상태)
- `org/` 조직 코드(S3 백엔드, `use_lockfile`)
- `scripts/gen-imports.sh` 콘솔·CLI로 만든 리소스의 import 블록 생성

계정 ID는 `org/terraform.tfvars`(커밋하지 않음)에 둔다. `terraform.tfvars.example` 참고.
