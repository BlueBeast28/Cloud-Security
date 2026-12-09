# ==========================================
# LAMBDA SECURITY GROUP
# ==========================================

resource "aws_security_group" "lambda" {

  name = "secureclaim-dev-lambda-sg"

  description = "Restricted network access for SecureClaim Lambda"

  vpc_id = aws_vpc.secureclaim.id

  tags = {
    Name      = "secureclaim-dev-lambda-sg"
    Component = "NetworkSecurity"
  }
}


# ==========================================
# ALLOW HTTPS TO S3
# ==========================================

resource "aws_vpc_security_group_egress_rule" "lambda_s3" {

  security_group_id = aws_security_group.lambda.id

  description = "Allow HTTPS to regional S3 service"

  prefix_list_id = data.aws_prefix_list.s3.id

  ip_protocol = "tcp"

  from_port = 443
  to_port   = 443
}


# ==========================================
# ALLOW HTTPS TO DYNAMODB
# ==========================================

resource "aws_vpc_security_group_egress_rule" "lambda_dynamodb" {

  security_group_id = aws_security_group.lambda.id

  description = "Allow HTTPS to regional DynamoDB service"

  prefix_list_id = data.aws_prefix_list.dynamodb.id

  ip_protocol = "tcp"

  from_port = 443
  to_port   = 443
}