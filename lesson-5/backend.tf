terraform {
  backend "s3" {
    bucket         = "annakotenko-devops-lesson-5-tfstate-215493805618"
    key            = "lesson-5/terraform.tfstate"
    region         = "eu-north-1"
    profile        = "admin"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}
