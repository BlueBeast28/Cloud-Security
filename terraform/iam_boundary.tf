# # ==========================================
# # WORKLOAD PERMISSIONS BOUNDARY
# # ==========================================

# resource "aws_iam_policy" "lambda_boundary" {

#   name = "${local.name_prefix}-lambda-boundary"

#   description = "Maximum permissions for SecureClaim workloads"

#   policy = jsonencode({

#     Version = "2012-10-17"

#     Statement = [

#       # ------------------------------------
#       # Maximum DynamoDB permissions
#       # ------------------------------------

#       {
#         Sid    = "AllowAppUsersRead"
#         Effect = "Allow"

#         Action = [
#           "dynamodb:GetItem"
#         ]

#         Resource = local.app_users_arn
#       },

#       {
#         Sid    = "AllowClaimsOperations"
#         Effect = "Allow"

#         Action = [
#           "dynamodb:GetItem",
#           "dynamodb:PutItem",
#           "dynamodb:UpdateItem",
#           "dynamodb:Query"
#         ]

#         Resource = local.claims_arn
#       },

#       {
#         Sid    = "AllowClaimsIndexQueries"
#         Effect = "Allow"

#         Action = [
#           "dynamodb:Query"
#         ]

#         Resource = local.claims_index_arns
#       },

#       # ------------------------------------
#       # Maximum S3 permissions
#       # ------------------------------------

#       # {
#       #   Sid    = "AllowDocumentOperations"
#       #   Effect = "Allow"

#       #   Action = [
#       #     "s3:GetObject",
#       #     "s3:PutObject",
#       #     "s3:DeleteObject"
#       #   ]

#       #   Resource = local.document_objects_arn
#       # },

#       # ------------------------------------
#       # Maximum KMS permissions for S3
#       # ------------------------------------

#       {
#         Sid    = "AllowDocumentEncryption"
#         Effect = "Allow"

#         Action = [
#           "kms:Encrypt",
#           "kms:Decrypt",
#           "kms:GenerateDataKey"
#         ]

#         Resource = local.secureclaim_kms_arn

#         Condition = {
#           StringEquals = {
#             "kms:ViaService" = "s3.${var.aws_region}.amazonaws.com"
#           }
#         }
#       },

#       # ------------------------------------
#       # Maximum KMS permissions for DynamoDB
#       # ------------------------------------

#       {
#         Sid    = "AllowDynamoDBDecryption"
#         Effect = "Allow"

#         Action = [
#           "kms:Decrypt"
#         ]

#         Resource = local.secureclaim_kms_arn

#         Condition = {
#           StringEquals = {
#             "kms:ViaService" = "dynamodb.${var.aws_region}.amazonaws.com"
#           }
#         }
#       },

#       # ------------------------------------
#       # Maximum KMS permissions
#       # ------------------------------------

#       {
#         Sid    = "AllowDocumentEncryption"
#         Effect = "Allow"

#         Action = [
#           "kms:Encrypt",
#           "kms:Decrypt",
#           "kms:GenerateDataKey"
#         ]

#         Resource = local.secureclaim_kms_arn

#         Condition = {
#           StringEquals = {
#             "kms:ViaService" = "s3.${var.aws_region}.amazonaws.com"
#           }
#         }
#       },

#       # ------------------------------------
#       # CloudWatch logging
#       # ------------------------------------

#       {
#         Sid    = "AllowApplicationLogging"
#         Effect = "Allow"

#         Action = [
#           "logs:CreateLogStream",
#           "logs:PutLogEvents"
#         ]

#         Resource = [
#           "arn:aws:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:log-group:/aws/lambda/${local.name_prefix}-*:log-stream:*"
#         ]
#       },

#       # ------------------------------------
#       # Lambda VPC networking
#       # ------------------------------------

#       {
#         Sid      = "AllowLambdaNetworking"
#         Effect   = "Allow"
#         Action   = local.lambda_vpc_actions
#         Resource = "*"
#       },

#       # ====================================
#       # EXPLICIT DENY GUARDRAILS
#       # ====================================

#       {
#         Sid    = "DenyPrivilegeEscalation"
#         Effect = "Deny"

#         Action = [
#           "iam:*",
#           "sts:AssumeRole",
#           "organizations:*"
#         ]

#         Resource = "*"
#       },

#       {
#         Sid    = "DenyAppUserModification"
#         Effect = "Deny"

#         Action = [
#           "dynamodb:PutItem",
#           "dynamodb:UpdateItem",
#           "dynamodb:DeleteItem",
#           "dynamodb:BatchWriteItem",
#           "dynamodb:TransactWriteItems",
#           "dynamodb:PartiQLInsert",
#           "dynamodb:PartiQLUpdate",
#           "dynamodb:PartiQLDelete"
#         ]

#         Resource = local.app_users_arn
#       },

#       {
#         Sid    = "DenyDatabaseDestruction"
#         Effect = "Deny"

#         Action = [
#           "dynamodb:DeleteTable",
#           "dynamodb:UpdateTable",
#           "dynamodb:DeleteItem",
#           "dynamodb:DeleteBackup",
#           "dynamodb:UpdateContinuousBackups"
#         ]

#         Resource = "*"
#       },

#       {
#         Sid    = "DenyAuditTampering"
#         Effect = "Deny"

#         Action = [
#           "logs:DeleteLogGroup",
#           "logs:DeleteLogStream",
#           "logs:PutRetentionPolicy",
#           "logs:DeleteRetentionPolicy",
#           "cloudtrail:StopLogging",
#           "cloudtrail:DeleteTrail",
#           "cloudtrail:UpdateTrail",
#           "cloudtrail:PutEventSelectors"
#         ]

#         Resource = "*"
#       },

#       {
#         Sid    = "DenyEncryptionTampering"
#         Effect = "Deny"

#         Action = [
#           "kms:DisableKey",
#           "kms:ScheduleKeyDeletion",
#           "kms:PutKeyPolicy",
#           "kms:DisableKeyRotation",
#           "kms:CreateGrant"
#         ]

#         Resource = "*"
#       },

#       {
#         Sid    = "DenyBucketAdministration"
#         Effect = "Deny"

#         Action = [
#           "s3:DeleteBucket",
#           "s3:PutBucketPolicy",
#           "s3:DeleteBucketPolicy",
#           "s3:PutBucketPublicAccessBlock",
#           "s3:PutBucketVersioning",
#           "s3:PutEncryptionConfiguration",
#           "s3:DeleteObjectVersion"
#         ]

#         Resource = "*"
#       },

#       {
#         Sid    = "DenyNetworkAdministration"
#         Effect = "Deny"

#         Action = [
#           "ec2:CreateVpc",
#           "ec2:DeleteVpc",
#           "ec2:CreateRoute",
#           "ec2:ReplaceRoute",
#           "ec2:DeleteRoute",
#           "ec2:CreateInternetGateway",
#           "ec2:AttachInternetGateway",
#           "ec2:CreateNatGateway",
#           "ec2:ModifyVpcEndpoint",
#           "ec2:AuthorizeSecurityGroupIngress",
#           "ec2:AuthorizeSecurityGroupEgress"
#         ]

#         Resource = "*"
#       },

#       {
#         Sid    = "DenyNetworkingCallsFromFunctionCode"
#         Effect = "Deny"

#         Action = local.lambda_vpc_actions

#         Resource = "*"

#         Condition = {
#           ArnLike = {
#             "lambda:SourceFunctionArn" = "arn:aws:lambda:${var.aws_region}:${data.aws_caller_identity.current.account_id}:function:${local.name_prefix}-*"
#           }
#         }
#       }
#     ]
#   })

#   tags = {
#     Component = "IAM"
#     Purpose   = "WorkloadPermissionBoundary"
#   }
# }



# ==========================================
# WORKLOAD PERMISSIONS BOUNDARY
# ==========================================

resource "aws_iam_policy" "lambda_boundary" {

  name = "${local.name_prefix}-lambda-boundary"

  description = "Maximum permissions for SecureClaim workloads"

  policy = jsonencode({

    Version = "2012-10-17"

    Statement = [

      # ------------------------------------
      # Maximum DynamoDB permissions
      # ------------------------------------

      {
        Sid    = "AllowAppUsersRead"
        Effect = "Allow"

        Action = [
          "dynamodb:GetItem"
        ]

        Resource = local.app_users_arn
      },

      {
        Sid    = "AllowClaimsOperations"
        Effect = "Allow"

        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:UpdateItem",
          "dynamodb:Query"
        ]

        Resource = local.claims_arn
      },

      {
        Sid    = "AllowClaimsIndexQueries"
        Effect = "Allow"

        Action = [
          "dynamodb:Query"
        ]

        Resource = local.claims_index_arns
      },


      # ------------------------------------
      # Maximum S3 permissions
      # ------------------------------------

      {
        Sid    = "AllowDocumentOperations"
        Effect = "Allow"

        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]

        Resource = local.document_objects_arn
      },


      # ------------------------------------
      # Maximum KMS permissions for S3
      # ------------------------------------

      {
        Sid    = "AllowDocumentEncryption"
        Effect = "Allow"

        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:GenerateDataKey"
        ]

        Resource = local.secureclaim_kms_arn

        Condition = {
          StringEquals = {
            "kms:ViaService" = "s3.${var.aws_region}.amazonaws.com"
          }
        }
      },


      # ------------------------------------
      # Maximum KMS permissions for DynamoDB
      # ------------------------------------

      {
        Sid    = "AllowDynamoDBDecryption"
        Effect = "Allow"

        Action = [
          "kms:Decrypt"
        ]

        Resource = local.secureclaim_kms_arn

        Condition = {
          StringEquals = {
            "kms:ViaService" = "dynamodb.${var.aws_region}.amazonaws.com"
          }
        }
      },


      # ------------------------------------
      # CloudWatch logging
      # ------------------------------------

      {
        Sid    = "AllowApplicationLogging"
        Effect = "Allow"

        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]

        Resource = [
          "arn:aws:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:log-group:/aws/lambda/${local.name_prefix}-*:log-stream:*"
        ]
      },


      # ------------------------------------
      # Lambda VPC networking
      # ------------------------------------

      {
        Sid      = "AllowLambdaNetworking"
        Effect   = "Allow"
        Action   = local.lambda_vpc_actions
        Resource = "*"
      },


      # ====================================
      # EXPLICIT DENY GUARDRAILS
      # ====================================

      # ------------------------------------
      # Prevent privilege escalation
      # ------------------------------------

      {
        Sid    = "DenyPrivilegeEscalation"
        Effect = "Deny"

        Action = [
          "iam:*",
          "sts:AssumeRole",
          "organizations:*"
        ]

        Resource = "*"
      },


      # ------------------------------------
      # Prevent application user modification
      # ------------------------------------

      {
        Sid    = "DenyAppUserModification"
        Effect = "Deny"

        Action = [
          "dynamodb:PutItem",
          "dynamodb:UpdateItem",
          "dynamodb:DeleteItem",
          "dynamodb:BatchWriteItem",
          "dynamodb:TransactWriteItems",
          "dynamodb:PartiQLInsert",
          "dynamodb:PartiQLUpdate",
          "dynamodb:PartiQLDelete"
        ]

        Resource = local.app_users_arn
      },


      # ------------------------------------
      # Prevent database destruction
      # ------------------------------------

      {
        Sid    = "DenyDatabaseDestruction"
        Effect = "Deny"

        Action = [
          "dynamodb:DeleteTable",
          "dynamodb:UpdateTable",
          "dynamodb:DeleteItem",
          "dynamodb:DeleteBackup",
          "dynamodb:UpdateContinuousBackups"
        ]

        Resource = "*"
      },


      # ------------------------------------
      # Prevent audit log tampering
      # ------------------------------------

      {
        Sid    = "DenyAuditTampering"
        Effect = "Deny"

        Action = [
          "logs:DeleteLogGroup",
          "logs:DeleteLogStream",
          "logs:PutRetentionPolicy",
          "logs:DeleteRetentionPolicy",
          "cloudtrail:StopLogging",
          "cloudtrail:DeleteTrail",
          "cloudtrail:UpdateTrail",
          "cloudtrail:PutEventSelectors"
        ]

        Resource = "*"
      },


      # ------------------------------------
      # Prevent encryption tampering
      # ------------------------------------

      {
        Sid    = "DenyEncryptionTampering"
        Effect = "Deny"

        Action = [
          "kms:DisableKey",
          "kms:ScheduleKeyDeletion",
          "kms:PutKeyPolicy",
          "kms:DisableKeyRotation",
          "kms:CreateGrant"
        ]

        Resource = "*"
      },


      # ------------------------------------
      # Prevent S3 bucket administration
      # ------------------------------------

      {
        Sid    = "DenyBucketAdministration"
        Effect = "Deny"

        Action = [
          "s3:DeleteBucket",
          "s3:PutBucketPolicy",
          "s3:DeleteBucketPolicy",
          "s3:PutBucketPublicAccessBlock",
          "s3:PutBucketVersioning",
          "s3:PutEncryptionConfiguration",
          "s3:DeleteObjectVersion"
        ]

        Resource = "*"
      },


      # ------------------------------------
      # Prevent network administration
      # ------------------------------------

      {
        Sid    = "DenyNetworkAdministration"
        Effect = "Deny"

        Action = [
          "ec2:CreateVpc",
          "ec2:DeleteVpc",
          "ec2:CreateRoute",
          "ec2:ReplaceRoute",
          "ec2:DeleteRoute",
          "ec2:CreateInternetGateway",
          "ec2:AttachInternetGateway",
          "ec2:CreateNatGateway",
          "ec2:ModifyVpcEndpoint",
          "ec2:AuthorizeSecurityGroupIngress",
          "ec2:AuthorizeSecurityGroupEgress"
        ]

        Resource = "*"
      },


      # ------------------------------------
      # Prevent networking API calls
      # directly from Lambda function code
      # ------------------------------------

      {
        Sid    = "DenyNetworkingCallsFromFunctionCode"
        Effect = "Deny"

        Action = local.lambda_vpc_actions

        Resource = "*"

        Condition = {
          ArnLike = {
            "lambda:SourceFunctionArn" = "arn:aws:lambda:${var.aws_region}:${data.aws_caller_identity.current.account_id}:function:${local.name_prefix}-*"
          }
        }
      }
    ]
  })

  tags = {
    Component = "IAM"
    Purpose   = "WorkloadPermissionBoundary"
  }
}
