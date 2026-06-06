resource "aws_dynamodb_table" "contacts" {
  name         = "${var.project_name}-contacts"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "contact_id"

  attribute {
    name = "contact_id"
    type = "S"
  }

  tags = {
    Project = var.project_name
  }
}
