terraform {
  backend "s3" {
    bucket       = "final-project-terraform-state-215493805618"
    key          = "final-project/infrastructure/terraform.tfstate"
    region       = "eu-north-1"
    profile      = "admin"
    encrypt      = true
    use_lockfile = true
  }
}
