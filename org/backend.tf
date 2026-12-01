terraform {
  required_version = ">= 1.11"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.0" }
  }
  backend "s3" {
    bucket       = "bc2-tfstate-2644"
    key          = "org/terraform.tfstate"
    region       = "ap-northeast-2"
    use_lockfile = true
  }
}
