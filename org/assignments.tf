locals {
  # Account Factory creates the customer account; look its ID up by name instead of committing it
  customer_a_account_id = one([for a in data.aws_organizations_organization.this.accounts : a.id if a.name == "bc2-customer-a"])

  assignments = {
    bc2_admin_3998    = { group = aws_identitystore_group.bc2_admins.group_id, ps = aws_ssoadmin_permission_set.bc2_admin.arn, account = var.workload_dev_account_id }
    bc2_readonly_3998 = { group = aws_identitystore_group.bc2_readonly.group_id, ps = aws_ssoadmin_permission_set.bc2_readonly.arn, account = var.workload_dev_account_id }
    bc2_readonly_3426 = { group = aws_identitystore_group.bc2_readonly.group_id, ps = aws_ssoadmin_permission_set.bc2_readonly.arn, account = var.audit_account_id }
    bc2_readonly_3253 = { group = aws_identitystore_group.bc2_readonly.group_id, ps = aws_ssoadmin_permission_set.bc2_readonly.arn, account = var.logarchive_account_id }
    customer_a_ro     = { group = aws_identitystore_group.bc2_customer_a_readonly.group_id, ps = aws_ssoadmin_permission_set.bc2_readonly.arn, account = local.customer_a_account_id }
    bc2_billing_5413  = { group = aws_identitystore_group.bc2_billing.group_id, ps = aws_ssoadmin_permission_set.bc2_billing.arn, account = var.mgmt_account_id }
  }
}

resource "aws_ssoadmin_account_assignment" "this" {
  for_each           = local.assignments
  instance_arn       = local.sso_instance_arn
  permission_set_arn = each.value.ps
  principal_id       = each.value.group
  principal_type     = "GROUP"
  target_id          = each.value.account
  target_type        = "AWS_ACCOUNT"
}
