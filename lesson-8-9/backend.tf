
terraform {
  backend "s3" {
    bucket         = "annakotenko-devops-lesson-8-9-tfstate-215493805618"
    key            = "lesson-8-9/terraform.tfstate"
    region         = "eu-north-1"
    profile        = "admin"
    encrypt        = true
    use_lockfile   = true
    dynamodb_table = "lesson-8-9-terraform-locks"
  }
}
