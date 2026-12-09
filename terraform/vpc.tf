# ==========================================
# SECURECLAIM VPC
# ==========================================

resource "aws_vpc" "secureclaim" {

  cidr_block = var.vpc_cidr

  instance_tenancy = "default"

  enable_dns_support   = true
  enable_dns_hostnames = true

  assign_generated_ipv6_cidr_block = false

  tags = {
    Name      = "secureclaim-dev-vpc"
    Component = "Network"
    Purpose   = "Isolated application network"
  }
}