resource "aws_controltower_landing_zone" "this" {
  manifest_json = templatefile("${path.module}/landing-zone.json.tftpl", {
    audit_account_id      = var.audit_account_id
    logarchive_account_id = var.logarchive_account_id
  })
  version           = "4.0"
  remediation_types = ["INHERITANCE_DRIFT"] # auto account enrollment
}
