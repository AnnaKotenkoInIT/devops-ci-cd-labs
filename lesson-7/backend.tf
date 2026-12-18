terraform {
  backend "s3" {
    bucket       = "annakotenko-devops-lesson-7-tfstate-215493805618"
    key          = "lesson-7/terraform.tfstate"
    region       = "eu-north-1"
    profile      = "admin"
    encrypt      = true
    use_lockfile = true
  }
}