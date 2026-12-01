locals {
  policies = {
    scp_region_lock         = { name = "bc2-scp-region-lock", type = "SERVICE_CONTROL_POLICY", file = "region-lock.json" }
    scp_require_project_tag = { name = "bc2-scp-require-project-tag", type = "SERVICE_CONTROL_POLICY", file = "require-tag.json" }
    tag_project             = { name = "bc2-tag-project", type = "TAG_POLICY", file = "tag-project.json" }
    rcp_deny_external       = { name = "bc2-rcp-deny-external", type = "RESOURCE_CONTROL_POLICY", file = "rcp-deny-external.json" }
  }
}

resource "aws_organizations_policy" "scp_region_lock" {
  name        = local.policies.scp_region_lock.name
  type        = local.policies.scp_region_lock.type
  description = "BootCamp2 ${local.policies.scp_region_lock.name}"
  content     = file("${path.module}/policies/${local.policies.scp_region_lock.file}")
  tags        = local.project_tag
}

resource "aws_organizations_policy" "scp_require_project_tag" {
  name        = local.policies.scp_require_project_tag.name
  type        = local.policies.scp_require_project_tag.type
  description = "BootCamp2 ${local.policies.scp_require_project_tag.name}"
  content     = file("${path.module}/policies/${local.policies.scp_require_project_tag.file}")
  tags        = local.project_tag
}

resource "aws_organizations_policy" "tag_project" {
  name        = local.policies.tag_project.name
  type        = local.policies.tag_project.type
  description = "BootCamp2 ${local.policies.tag_project.name}"
  content     = file("${path.module}/policies/${local.policies.tag_project.file}")
  tags        = local.project_tag
}

resource "aws_organizations_policy" "rcp_deny_external" {
  name        = local.policies.rcp_deny_external.name
  type        = local.policies.rcp_deny_external.type
  description = "BootCamp2 ${local.policies.rcp_deny_external.name}"
  content     = file("${path.module}/policies/${local.policies.rcp_deny_external.file}")
  tags        = local.project_tag
}

resource "aws_organizations_policy" "decl_imdsv2" {
  name    = "bc2-decl-imdsv2"
  type    = "DECLARATIVE_POLICY_EC2"
  content = file("${path.module}/policies/decl-imdsv2.json")
}

resource "aws_organizations_policy_attachment" "scp_region_lock_workloads" {
  policy_id = aws_organizations_policy.scp_region_lock.id
  target_id = aws_organizations_organizational_unit.workloads.id
}

resource "aws_organizations_policy_attachment" "scp_require_project_tag_workloads" {
  policy_id = aws_organizations_policy.scp_require_project_tag.id
  target_id = aws_organizations_organizational_unit.workloads.id
}

resource "aws_organizations_policy_attachment" "tag_project_workloads" {
  policy_id = aws_organizations_policy.tag_project.id
  target_id = aws_organizations_organizational_unit.workloads.id
}

resource "aws_organizations_policy_attachment" "rcp_deny_external_workloads" {
  policy_id = aws_organizations_policy.rcp_deny_external.id
  target_id = aws_organizations_organizational_unit.workloads.id
}

resource "aws_organizations_policy_attachment" "decl_imdsv2_workloads" {
  policy_id = aws_organizations_policy.decl_imdsv2.id
  target_id = aws_organizations_organizational_unit.workloads.id
}
