resource "aws_s3_bucket" "sample_bucket" {
  bucket = "${var.project_name}-bucket-practica-jikkosoft"
}

resource "aws_s3_bucket_lifecycle_configuration" "sample_bucket_lifecycle" {
  bucket = aws_s3_bucket.sample_bucket.id

  rule {
    id     = "transition-to-ia"
    status = "Enabled"

    filter {}

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }
  }
}

resource "aws_s3_object" "sample_object" {
  bucket = aws_s3_bucket.sample_bucket.id
  key    = "ejemplo_de_carga_s3.txt"
  content = var.sample_file_content
  etag   = filemd5("ejemplo_de_carga_s3.txt")
}