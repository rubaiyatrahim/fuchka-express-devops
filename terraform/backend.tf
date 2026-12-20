terraform {
  required_version = ">= 1.5.0"

  backend "s3" {
    bucket         = "rubaiyatrahim-fuchka-tfstate"
    key            = "eid-rush/terraform.tfstate"
    region         = "ap-southeast-1"
    dynamodb_table = "fuchka-tfstate-lock"
    encrypt        = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}
