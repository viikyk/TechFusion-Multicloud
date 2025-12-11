terraform {
  required_version = ">= 1.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

provider "azurerm" {
  features {}
}

module "vpc" {
  source = "./modules/aws/vpc"

  vpc_cidr           = var.vpc_cidr
  public_subnet_cidr = var.public_subnet_cidr
  tags               = var.tags
  aws_region         = var.aws_region
}

module "aws_data" {
  source = "./modules/aws/data_services"
  tags   = var.tags
}

module "azure" {
  source = "./modules/Azure"

  location    = var.azure_location
  vnet_cidr   = var.azure_vnet_cidr
  subnet_cidr = var.azure_subnet_cidr

  s3_bucket_name      = module.aws_data.raw_data_bucket_name
  dynamodb_table_name = module.aws_data.dynamodb_table_name
}

module "ec2" {
  source = "./modules/aws/ec2"

  vpc_id    = module.vpc.vpc_id
  subnet_id = module.vpc.subnet_id
  tags      = var.tags
}