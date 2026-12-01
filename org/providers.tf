variable "workload_dev_account_id" { type = string }

provider "aws" {
  region = "ap-northeast-2"
}

provider "aws" {
  alias  = "workload_dev"
  region = "ap-northeast-2"
  assume_role {
    role_arn = "arn:aws:iam::${var.workload_dev_account_id}:role/AWSControlTowerExecution"
  }
  default_tags { tags = { Project = "bootcamp2", Owner = "bc2-admin" } }
}
