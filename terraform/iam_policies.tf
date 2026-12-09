# # # ==========================================
# # # FUNCTION-SPECIFIC PERMISSIONS
# # # ==========================================

# # locals {

# #   app_users_read = {
# #     Sid      = "ReadApplicationUser"
# #     Effect   = "Allow"
# #     Action   = ["dynamodb:GetItem"]
# #     Resource = local.app_users_arn
# #   }

# #   claims_read = {
# #     Sid      = "ReadClaim"
# #     Effect   = "Allow"
# #     Action   = ["dynamodb:GetItem"]
# #     Resource = local.claims_arn
# #   }

# #   claims_create = {
# #     Sid      = "CreateClaim"
# #     Effect   = "Allow"
# #     Action   = ["dynamodb:PutItem"]
# #     Resource = local.claims_arn
# #   }

# #   claims_update = {
# #     Sid      = "UpdateClaim"
# #     Effect   = "Allow"
# #     Action   = ["dynamodb:UpdateItem"]
# #     Resource = local.claims_arn
# #   }

# #   claims_query = {
# #     Sid      = "QueryClaims"
# #     Effect   = "Allow"
# #     Action   = ["dynamodb:Query"]
# #     Resource = local.claims_index_arns
# #   }

# #   document_upload = {
# #     Sid    = "UploadClaimDocument"
# #     Effect = "Allow"

# #     Action = [
# #       "s3:PutObject",
# #       "s3:DeleteObject"
# #     ]

# #     Resource = local.document_objects_arn
# #   }

# #   document_download = {
# #     Sid      = "DownloadClaimDocument"
# #     Effect   = "Allow"
# #     Action   = ["s3:GetObject"]
# #     Resource = local.document_objects_arn
# #   }

# #   kms_encrypt = {
# #     Sid    = "EncryptClaimDocument"
# #     Effect = "Allow"

# #     Action = [
# #       "kms:GenerateDataKey"
# #     ]

# #     Resource = local.secureclaim_kms_arn

# #     Condition = {
# #       StringEquals = {
# #         "kms:ViaService" = "s3.${var.aws_region}.amazonaws.com"
# #       }
# #     }
# #   }

# #   kms_decrypt = {
# #     Sid      = "DecryptClaimDocument"
# #     Effect   = "Allow"
# #     Action   = ["kms:Decrypt"]
# #     Resource = local.secureclaim_kms_arn

# #     Condition = {
# #       StringEquals = {
# #         "kms:ViaService" = "s3.${var.aws_region}.amazonaws.com"
# #       }
# #     }
# #   }


# #   # ========================================
# #   # PERMISSION MAPPING
# #   # ========================================

# #   function_permissions = {

# #     "submit-claim" = [
# #       local.app_users_read,
# #       local.claims_create,
# #       local.document_upload,
# #       local.kms_encrypt
# #     ]

# #     "list-claims" = [
# #       local.app_users_read,
# #       local.claims_query
# #     ]

# #     "get-claim" = [
# #       local.app_users_read,
# #       local.claims_read
# #     ]

# #     "download-document" = [
# #       local.app_users_read,
# #       local.claims_read,
# #       local.document_download,
# #       local.kms_decrypt
# #     ]

# #     "review-claim" = [
# #       local.app_users_read,
# #       local.claims_read,
# #       local.claims_update
# #     ]

# #     "decide-claim" = [
# #       local.app_users_read,
# #       local.claims_read,
# #       local.claims_update
# #     ]

# #     "get-profile" = [
# #       local.app_users_read
# #     ]

# #     "health" = []
# #   }
# # }


# # # ==========================================
# # # CREATE FUNCTION-SPECIFIC INLINE POLICIES
# # # ==========================================

# # resource "aws_iam_role_policy" "lambda_permissions" {

# #   for_each = local.lambda_functions

# #   name = "${local.name_prefix}-${each.key}-permissions"

# #   role = aws_iam_role.lambda[each.key].name

# #   policy = jsonencode({

# #     Version = "2012-10-17"

# #     Statement = concat(

# #       [
# #         {
# #           Sid    = "AllowFunctionLogging"
# #           Effect = "Allow"

# #           Action = [
# #             "logs:CreateLogStream",
# #             "logs:PutLogEvents"
# #           ]

# #           Resource = [
# #             "arn:aws:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:log-group:/aws/lambda/${local.name_prefix}-${each.key}:log-stream:*"
# #           ]
# #         },

# #         {
# #           Sid      = "AllowVpcNetworking"
# #           Effect   = "Allow"
# #           Action   = local.lambda_vpc_actions
# #           Resource = "*"
# #         }
# #       ],

# #       local.function_permissions[each.key]
# #     )
# #   })
# # }




# # ==========================================
# # FUNCTION-SPECIFIC PERMISSIONS
# # ==========================================

# locals {

#   app_users_read = {
#     Sid      = "ReadApplicationUser"
#     Effect   = "Allow"
#     Action   = ["dynamodb:GetItem"]
#     Resource = local.app_users_arn
#   }

#   claims_read = {
#     Sid      = "ReadClaim"
#     Effect   = "Allow"
#     Action   = ["dynamodb:GetItem"]
#     Resource = local.claims_arn
#   }

#   claims_create = {
#     Sid      = "CreateClaim"
#     Effect   = "Allow"
#     Action   = ["dynamodb:PutItem"]
#     Resource = local.claims_arn
#   }

#   claims_update = {
#     Sid      = "UpdateClaim"
#     Effect   = "Allow"
#     Action   = ["dynamodb:UpdateItem"]
#     Resource = local.claims_arn
#   }

#   claims_query = {
#     Sid      = "QueryClaims"
#     Effect   = "Allow"
#     Action   = ["dynamodb:Query"]
#     Resource = local.claims_index_arns
#   }

#   document_upload = {
#     Sid    = "UploadClaimDocument"
#     Effect = "Allow"

#     Action = [
#       "s3:PutObject",
#       "s3:DeleteObject"
#     ]

#     Resource = local.document_objects_arn
#   }

#   document_download = {
#     Sid      = "DownloadClaimDocument"
#     Effect   = "Allow"
#     Action   = ["s3:GetObject"]
#     Resource = local.document_objects_arn
#   }

#   # UPDATED KMS UPLOAD PERMISSIONS

#   kms_encrypt = {
#     Sid    = "EncryptClaimDocument"
#     Effect = "Allow"

#     Action = [
#       "kms:GenerateDataKey",
#       "kms:Decrypt"
#     ]

#     Resource = local.secureclaim_kms_arn

#     Condition = {
#       StringEquals = {
#         "kms:ViaService" = "s3.${var.aws_region}.amazonaws.com"
#       }
#     }
#   }

#   kms_decrypt = {
#     Sid      = "DecryptClaimDocument"
#     Effect   = "Allow"
#     Action   = ["kms:Decrypt"]
#     Resource = local.secureclaim_kms_arn

#     Condition = {
#       StringEquals = {
#         "kms:ViaService" = "s3.${var.aws_region}.amazonaws.com"
#       }
#     }
#   }


#   # ========================================
#   # PERMISSION MAPPING
#   # ========================================

#   function_permissions = {

#     "submit-claim" = [
#       local.app_users_read,
#       local.claims_create,
#       local.document_upload,
#       local.kms_encrypt
#     ]

#     "list-claims" = [
#       local.app_users_read,
#       local.claims_query
#     ]

#     "get-claim" = [
#       local.app_users_read,
#       local.claims_read
#     ]

#     "download-document" = [
#       local.app_users_read,
#       local.claims_read,
#       local.document_download,
#       local.kms_decrypt
#     ]

#     "review-claim" = [
#       local.app_users_read,
#       local.claims_read,
#       local.claims_update
#     ]

#     "decide-claim" = [
#       local.app_users_read,
#       local.claims_read,
#       local.claims_update
#     ]

#     "get-profile" = [
#       local.app_users_read
#     ]

#     "health" = []
#   }
# }


# # ==========================================
# # CREATE FUNCTION-SPECIFIC INLINE POLICIES
# # ==========================================

# resource "aws_iam_role_policy" "lambda_permissions" {

#   for_each = local.lambda_functions

#   name = "${local.name_prefix}-${each.key}-permissions"

#   role = aws_iam_role.lambda[each.key].name

#   policy = jsonencode({

#     Version = "2012-10-17"

#     Statement = concat(

#       [
#         {
#           Sid    = "AllowFunctionLogging"
#           Effect = "Allow"

#           Action = [
#             "logs:CreateLogStream",
#             "logs:PutLogEvents"
#           ]

#           Resource = [
#             "arn:aws:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:log-group:/aws/lambda/${local.name_prefix}-${each.key}:log-stream:*"
#           ]
#         },

#         {
#           Sid      = "AllowVpcNetworking"
#           Effect   = "Allow"
#           Action   = local.lambda_vpc_actions
#           Resource = "*"
#         }
#       ],

#       local.function_permissions[each.key]
#     )
#   })
# }


# ==========================================
# FUNCTION-SPECIFIC PERMISSIONS
# ==========================================

locals {

  # ----------------------------------------
  # DynamoDB permissions
  # ----------------------------------------

  app_users_read = {
    Sid      = "ReadApplicationUser"
    Effect   = "Allow"
    Action   = ["dynamodb:GetItem"]
    Resource = local.app_users_arn
  }

  claims_read = {
    Sid      = "ReadClaim"
    Effect   = "Allow"
    Action   = ["dynamodb:GetItem"]
    Resource = local.claims_arn
  }

  claims_create = {
    Sid      = "CreateClaim"
    Effect   = "Allow"
    Action   = ["dynamodb:PutItem"]
    Resource = local.claims_arn
  }

  claims_update = {
    Sid      = "UpdateClaim"
    Effect   = "Allow"
    Action   = ["dynamodb:UpdateItem"]
    Resource = local.claims_arn
  }

  claims_query = {
    Sid      = "QueryClaims"
    Effect   = "Allow"
    Action   = ["dynamodb:Query"]
    Resource = local.claims_index_arns
  }


  # ----------------------------------------
  # S3 document permissions
  # ----------------------------------------

  document_upload = {
    Sid    = "UploadClaimDocument"
    Effect = "Allow"

    Action = [
      "s3:PutObject",
      "s3:DeleteObject"
    ]

    Resource = local.document_objects_arn
  }

  document_download = {
    Sid      = "DownloadClaimDocument"
    Effect   = "Allow"
    Action   = ["s3:GetObject"]
    Resource = local.document_objects_arn
  }


  # ----------------------------------------
  # KMS permissions for S3 upload
  # ----------------------------------------

  kms_encrypt = {
    Sid    = "EncryptClaimDocument"
    Effect = "Allow"

    Action = [
      "kms:GenerateDataKey",
      "kms:Decrypt"
    ]

    Resource = local.secureclaim_kms_arn

    Condition = {
      StringEquals = {
        "kms:ViaService" = "s3.${var.aws_region}.amazonaws.com"
      }
    }
  }


  # ----------------------------------------
  # KMS permissions for S3 download
  # ----------------------------------------

  kms_decrypt = {
    Sid      = "DecryptClaimDocument"
    Effect   = "Allow"
    Action   = ["kms:Decrypt"]
    Resource = local.secureclaim_kms_arn

    Condition = {
      StringEquals = {
        "kms:ViaService" = "s3.${var.aws_region}.amazonaws.com"
      }
    }
  }


  # ----------------------------------------
  # NEW: KMS permissions for DynamoDB
  # ----------------------------------------

  kms_dynamodb_decrypt = {
    Sid    = "DecryptDynamoDBData"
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
  }


  # ========================================
  # FUNCTION-SPECIFIC PERMISSION MAPPING
  # ========================================

  function_permissions = {

    "submit-claim" = [
      local.app_users_read,
      local.claims_create,
      local.document_upload,
      local.kms_encrypt,
      local.kms_dynamodb_decrypt
    ]

    "list-claims" = [
      local.app_users_read,
      local.claims_query,
      local.kms_dynamodb_decrypt
    ]

    "get-claim" = [
      local.app_users_read,
      local.claims_read,
      local.kms_dynamodb_decrypt
    ]

    "download-document" = [
      local.app_users_read,
      local.claims_read,
      local.document_download,
      local.kms_decrypt,
      local.kms_dynamodb_decrypt
    ]

    "review-claim" = [
      local.app_users_read,
      local.claims_read,
      local.claims_update,
      local.kms_dynamodb_decrypt
    ]

    "decide-claim" = [
      local.app_users_read,
      local.claims_read,
      local.claims_update,
      local.kms_dynamodb_decrypt
    ]

    "get-profile" = [
      local.app_users_read,
      local.kms_dynamodb_decrypt
    ]

    "health" = []
  }
}


# ==========================================
# CREATE FUNCTION-SPECIFIC INLINE POLICIES
# ==========================================

resource "aws_iam_role_policy" "lambda_permissions" {

  for_each = local.lambda_functions

  name = "${local.name_prefix}-${each.key}-permissions"

  role = aws_iam_role.lambda[each.key].name

  policy = jsonencode({

    Version = "2012-10-17"

    Statement = concat(

      [
        {
          Sid    = "AllowFunctionLogging"
          Effect = "Allow"

          Action = [
            "logs:CreateLogStream",
            "logs:PutLogEvents"
          ]

          Resource = [
            "arn:aws:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:log-group:/aws/lambda/${local.name_prefix}-${each.key}:log-stream:*"
          ]
        },

        {
          Sid      = "AllowVpcNetworking"
          Effect   = "Allow"
          Action   = local.lambda_vpc_actions
          Resource = "*"
        }
      ],

      local.function_permissions[each.key]
    )
  })
}
