resource "aws_identitystore_group" "bc2_admins" {
  identity_store_id = local.identity_store_id
  display_name      = "BC2-Admins"
}

resource "aws_identitystore_group" "bc2_readonly" {
  identity_store_id = local.identity_store_id
  display_name      = "BC2-ReadOnly"
}

resource "aws_identitystore_group" "bc2_billing" {
  identity_store_id = local.identity_store_id
  display_name      = "BC2-Billing"
}

resource "aws_identitystore_group" "bc2_customer_a_readonly" {
  identity_store_id = local.identity_store_id
  display_name      = "BC2-CustomerA-ReadOnly"
  description       = "Customer A read-only access to its own account"
}

resource "aws_ssoadmin_permission_set" "bc2_admin" {
  name             = "BC2-Admin"
  instance_arn     = local.sso_instance_arn
  session_duration = "PT1H"
  tags             = local.project_tag
}

resource "aws_ssoadmin_permission_set" "bc2_readonly" {
  name             = "BC2-ReadOnly"
  instance_arn     = local.sso_instance_arn
  session_duration = "PT4H"
  tags             = local.project_tag
}

resource "aws_ssoadmin_permission_set" "bc2_billing" {
  name             = "BC2-Billing"
  instance_arn     = local.sso_instance_arn
  session_duration = "PT4H"
  tags             = local.project_tag
}

resource "aws_ssoadmin_managed_policy_attachment" "bc2_admin" {
  instance_arn       = local.sso_instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.bc2_admin.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

resource "aws_ssoadmin_managed_policy_attachment" "bc2_readonly" {
  instance_arn       = local.sso_instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.bc2_readonly.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

resource "aws_ssoadmin_managed_policy_attachment" "bc2_billing" {
  instance_arn       = local.sso_instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.bc2_billing.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/job-function/Billing"
}
