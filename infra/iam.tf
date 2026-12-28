resource "aws_iam_role" "snowflake_read" {
  name = "snowflake-cdebite-raw-read"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        AWS = "arn:aws:iam::772721871315:user/wuo62000-s"
      }
      Action = "sts:AssumeRole"
      Condition = {
        StringEquals = {
          "sts:ExternalId" = "BZ29164_SFCRole=4_rRo6p7e5h2yqtM7ZA6z0z/WjcNI="
        }
      }
    }]
  })
}

resource "aws_iam_role_policy" "snowflake_s3_read" {
  name = "snowflake-bronze-read"
  
  role = aws_iam_role.snowflake_read.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "s3:GetObject",
        "s3:GetBucketLocation",
        "s3:ListBucket"
      ]
      Resource = [
        "arn:aws:s3:::cdebite-datalakehouse",
        "arn:aws:s3:::cdebite-datalakehouse/bronze/*"
      ]
    }]
  })
}