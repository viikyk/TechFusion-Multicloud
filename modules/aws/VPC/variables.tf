variable "vpc_cidr" {
  type = string
}

variable "public_subnet_cidr" {
  type = list(string)
}

variable "tags" {
  type = map(string)
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}