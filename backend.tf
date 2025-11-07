terraform {
  backend "s3" {
    bucket = "flashing-tool-tfstate"
    key            = "flashing-tool/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "apa-coi-tfstate-lock"
    encrypt        = true
    profile        = "default"
  }
}