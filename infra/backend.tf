terraform {
  backend "s3" {
    bucket = "cdebite-statefile"
    key    = "terraform/infra.tfstate"
    region = "eu-central-1"
  }
}
