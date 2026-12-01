# B2-09: GitHub Actions -> AWS (OIDC). No long-lived access keys.
# Repositories created after 2026-07-15 use the immutable subject format:
#   repo:<owner>@<owner_id>/<repo>@<repo_id>:...
# IDs: GitHub REST API (GET /repos/{owner}/{repo} -> owner.id, id).
variable "github_repo_subject" {
  type    = string
  default = "gureumtraveler@49170254/bc2-org@1479777018"
}

locals {
  gh_oidc_host = "token.actions.githubusercontent.com"
  state_bucket = "bc2-tfstate-2644"
}

resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://${local.gh_oidc_host}"
  client_id_list = ["sts.amazonaws.com"]
  tags           = local.project_tag
}

# --- plan role: pull requests only, read-only + state lock file ---
data "aws_iam_policy_document" "gha_plan_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.gh_oidc_host}:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.gh_oidc_host}:sub"
      values   = ["repo:${var.github_repo_subject}:pull_request"]
    }
  }
}

resource "aws_iam_role" "gha_plan" {
  name                 = "bc2-gha-plan"
  assume_role_policy   = data.aws_iam_policy_document.gha_plan_trust.json
  max_session_duration = 3600
  tags                 = local.project_tag
}

resource "aws_iam_role_policy_attachment" "gha_plan_readonly" {
  role       = aws_iam_role.gha_plan.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

data "aws_iam_policy_document" "gha_plan_state" {
  statement {
    sid       = "StateRead"
    actions   = ["s3:GetObject", "s3:ListBucket"]
    resources = ["arn:aws:s3:::${local.state_bucket}", "arn:aws:s3:::${local.state_bucket}/org/*"]
  }
  # ReadOnlyAccess does not include these (measured: plan failed on GetLandingZone, then ListTagsForResource).
  statement {
    sid       = "ControlTowerRead"
    actions   = ["controltower:GetLandingZone", "controltower:ListLandingZones", "controltower:ListTagsForResource"]
    resources = ["*"]
  }
  statement {
    sid       = "LockFileOnly"
    actions   = ["s3:PutObject", "s3:DeleteObject"]
    resources = ["arn:aws:s3:::${local.state_bucket}/org/terraform.tfstate.tflock"]
  }
}

resource "aws_iam_role_policy" "gha_plan_state" {
  name   = "tfstate-lock"
  role   = aws_iam_role.gha_plan.id
  policy = data.aws_iam_policy_document.gha_plan_state.json
}

# --- apply role: only jobs running in the "production" environment ---
data "aws_iam_policy_document" "gha_apply_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.gh_oidc_host}:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.gh_oidc_host}:sub"
      values   = ["repo:${var.github_repo_subject}:environment:production"]
    }
  }
}

resource "aws_iam_role" "gha_apply" {
  name                 = "bc2-gha-apply"
  assume_role_policy   = data.aws_iam_policy_document.gha_apply_trust.json
  max_session_duration = 3600
  tags                 = local.project_tag
}

# Org, Identity Center and Control Tower changes need broad rights in the management account.
resource "aws_iam_role_policy_attachment" "gha_apply_admin" {
  role       = aws_iam_role.gha_apply.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

output "gha_plan_role_arn" { value = aws_iam_role.gha_plan.arn }
output "gha_apply_role_arn" { value = aws_iam_role.gha_apply.arn }
