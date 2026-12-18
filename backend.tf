terraform {
  backend "s3" {
    bucket       = "tfstate-ec2-runner-821444936369"
    key          = "ec2-runner/terraform.tfstate"
    region       = "us-east-2"
    encrypt      = true
    use_lockfile = true # S3 native state locking
  }
}