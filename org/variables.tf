variable "mgmt_account_id" { type = string }
variable "audit_account_id" { type = string }
variable "logarchive_account_id" { type = string }

data "aws_organizations_organization" "this" {}
data "aws_ssoadmin_instances" "this" {}

locals {
  root_id           = data.aws_organizations_organization.this.roots[0].id
  sso_instance_arn  = tolist(data.aws_ssoadmin_instances.this.arns)[0]
  identity_store_id = tolist(data.aws_ssoadmin_instances.this.identity_store_ids)[0]
  project_tag       = { Project = "bootcamp2" }
}
