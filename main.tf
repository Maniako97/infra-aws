terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 4.0"
    }
  }
  required_version = ">= 1.2.0"
}

provider "aws" {
  region = var.aws_region
}

module "aws_infra" {
  source = "./aws"

  aws_region           = var.aws_region
  project_name         = var.project_name
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  instance_type        = var.instance_type
  key_pair_name        = var.key_pair_name
  sample_file_content  = var.sample_file_content
}