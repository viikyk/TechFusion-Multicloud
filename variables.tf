variable "aws_region" {
  description = "Região AWS"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR da VPC AWS"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR da subnet pública AWS"
  type        = list(string)
  default     = ["10.0.1.0/24"]
}

variable "azure_location" {
  description = "Região Azure"
  type        = string
  default     = "Central US"  # ⬅️ REGIÃO CORRIGIDA - alternativa: "West US 2"
}

variable "azure_vnet_cidr" {
  description = "CIDR da VNet Azure"
  type        = string
  default     = "10.1.0.0/16"
}

variable "azure_subnet_cidr" {
  description = "CIDR da subnet Azure"
  type        = list(string)
  default     = ["10.1.1.0/24"]
}

variable "tags" {
  description = "Tags globais"
  type        = map(string)
  default = {
    Project     = "TechFusion"
    Environment = "Lab"
    CostCenter  = "FreeTier"
  }
}