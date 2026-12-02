terraform {
  backend "s3" {
    bucket       = "cloud5-bootstrap-tfstate-698225704125"
    key          = "test/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}