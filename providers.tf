terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "6.27.0"
    }
    wiz = {
      source = "tf.app.wiz.io/wizsec/wiz"
    }
  }
  backend "s3" {
    bucket = "grant-terraform-state"
    key    = "terraform-aws-odl-baseline"
    region = "ap-southeast-2"
    assume_role = {
      role_arn = "arn:aws:iam::495078824317:role/terraform_state_access"
    }
  }
}