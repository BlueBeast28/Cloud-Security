# ==========================================
# PRIVATE ROUTE TABLE 1
# ==========================================

resource "aws_route_table" "private_1" {

  vpc_id = aws_vpc.secureclaim.id

  tags = {
    Name      = "secureclaim-dev-private-rt-1"
    Component = "Network"
    Tier      = "Private"
  }
}


# ==========================================
# PRIVATE ROUTE TABLE 2
# ==========================================

resource "aws_route_table" "private_2" {

  vpc_id = aws_vpc.secureclaim.id

  tags = {
    Name      = "secureclaim-dev-private-rt-2"
    Component = "Network"
    Tier      = "Private"
  }
}


# ==========================================
# SUBNET ROUTE TABLE ASSOCIATIONS
# ==========================================

resource "aws_route_table_association" "private_1" {

  subnet_id = aws_subnet.private_1.id

  route_table_id = aws_route_table.private_1.id
}


resource "aws_route_table_association" "private_2" {

  subnet_id = aws_subnet.private_2.id

  route_table_id = aws_route_table.private_2.id
}