# ==========================================
# S3 GATEWAY VPC ENDPOINT
# ==========================================

resource "aws_vpc_endpoint" "s3" {

  vpc_id = aws_vpc.secureclaim.id

  service_name = "com.amazonaws.${var.aws_region}.s3"

  vpc_endpoint_type = "Gateway"

  route_table_ids = [
    aws_route_table.private_1.id,
    aws_route_table.private_2.id
  ]

  policy = jsonencode({

    Version = "2012-10-17"

    Statement = [
      {
        Sid       = "AllowSecureClaimDocuments"
        Effect    = "Allow"
        Principal = "*"

        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]

        Resource = [
          "${data.aws_s3_bucket.documents.arn}/*"
        ]
      }
    ]
  })

  tags = {
    Name      = "secureclaim-dev-s3-endpoint"
    Component = "Network"
  }
}


# ==========================================
# DYNAMODB GATEWAY VPC ENDPOINT
# ==========================================

resource "aws_vpc_endpoint" "dynamodb" {

  vpc_id = aws_vpc.secureclaim.id

  service_name = "com.amazonaws.${var.aws_region}.dynamodb"

  vpc_endpoint_type = "Gateway"

  route_table_ids = [
    aws_route_table.private_1.id,
    aws_route_table.private_2.id
  ]

  policy = jsonencode({

    Version = "2012-10-17"

    Statement = [

      {
        Sid       = "AllowAppUsersReadOnly"
        Effect    = "Allow"
        Principal = "*"

        Action = [
          "dynamodb:GetItem"
        ]

        Resource = [
          aws_dynamodb_table.app_users.arn
        ]
      },

      {
        Sid       = "AllowClaimsOperations"
        Effect    = "Allow"
        Principal = "*"

        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:UpdateItem",
          "dynamodb:Query"
        ]

        Resource = [
          aws_dynamodb_table.claims.arn
        ]
      },

      {
        Sid       = "AllowClaimsIndexQueries"
        Effect    = "Allow"
        Principal = "*"

        Action = [
          "dynamodb:Query"
        ]

        Resource = [
          "${aws_dynamodb_table.claims.arn}/index/TenantIndex",
          "${aws_dynamodb_table.claims.arn}/index/ClaimantIndex"
        ]
      }
    ]
  })

  tags = {
    Name      = "secureclaim-dev-dynamodb-endpoint"
    Component = "Network"
  }
}