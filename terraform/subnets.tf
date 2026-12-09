# ==========================================
# PRIVATE SUBNET 1
# ==========================================

resource "aws_subnet" "private_1" {

  vpc_id = aws_vpc.secureclaim.id

  cidr_block = var.private_subnet_1_cidr

  availability_zone = (
    data.aws_availability_zones.available.names[0]
  )

  map_public_ip_on_launch = false

  assign_ipv6_address_on_creation = false

  tags = {
    Name      = "secureclaim-dev-private-subnet-1"
    Component = "Network"
    Tier      = "Private"
  }
}


# ==========================================
# PRIVATE SUBNET 2
# ==========================================

resource "aws_subnet" "private_2" {

  vpc_id = aws_vpc.secureclaim.id

  cidr_block = var.private_subnet_2_cidr

  availability_zone = (
    data.aws_availability_zones.available.names[1]
  )

  map_public_ip_on_launch = false

  assign_ipv6_address_on_creation = false

  tags = {
    Name      = "secureclaim-dev-private-subnet-2"
    Component = "Network"
    Tier      = "Private"
  }
}