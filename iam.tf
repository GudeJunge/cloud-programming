data "aws_iam_policy_document" "lambda_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "lambda_exec" {
  name               = "${var.project_name}-lambda-exec"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
}

# DynamoDB Least Privilege Policy
data "aws_iam_policy_document" "dynamodb_put_only" {
  statement {
    actions   = ["dynamodb:PutItem"]
    resources = [aws_dynamodb_table.contacts.arn]
  }
}

resource "aws_iam_policy" "dynamodb_put_only" {
  name        = "${var.project_name}-dynamodb-put"
  description = "Allows PutItem to the contacts table only"
  policy      = data.aws_iam_policy_document.dynamodb_put_only.json
}

resource "aws_iam_role_policy_attachment" "dynamodb_put_only_attach" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = aws_iam_policy.dynamodb_put_only.arn
}

# CloudWatch Logs Policy
resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}
