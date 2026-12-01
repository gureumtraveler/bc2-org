resource "aws_organizations_organizational_unit" "workloads" {
  name      = "Workloads"
  parent_id = local.root_id
  tags      = local.project_tag
}

resource "aws_organizations_organizational_unit" "policy_staging" {
  name      = "Policy-Staging"
  parent_id = local.root_id
  tags      = local.project_tag
}

resource "aws_organizations_organizational_unit" "suspended" {
  name      = "Suspended"
  parent_id = local.root_id
  tags      = local.project_tag
}

# OUs managed by Control Tower: keep name only, ignore tag changes
resource "aws_organizations_organizational_unit" "security" {
  name      = "Security"
  parent_id = local.root_id
  lifecycle { ignore_changes = [tags] }
}

resource "aws_organizations_organizational_unit" "sandbox" {
  name      = "Sandbox"
  parent_id = local.root_id
  lifecycle { ignore_changes = [tags] }
}
