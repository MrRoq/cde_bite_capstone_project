resource "aws_s3_bucket" "example" {
  bucket = "cdebite-datalakehouse"

  tags = {
    Name        = "cdebite_project"
    Owner = "Roqeeb_Olaniran"
  }
}

resource "aws_s3_bucket_versioning" "example" {
  bucket = aws_s3_bucket.example.id

  versioning_configuration {
    status = "Enabled"
  }
}
