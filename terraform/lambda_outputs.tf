# ==========================================
# LAMBDA OUTPUTS
# ==========================================

output "lambda_function_names" {

  description = "Lambda function names"

  value = {
    for name, function in aws_lambda_function.secureclaim :
    name => function.function_name
  }
}


output "lambda_function_arns" {

  description = "Lambda function ARNs"

  value = {
    for name, function in aws_lambda_function.secureclaim :
    name => function.arn
  }
}


output "lambda_invoke_arns" {

  description = "Lambda invocation ARNs"

  value = {
    for name, function in aws_lambda_function.secureclaim :
    name => function.invoke_arn
  }
}