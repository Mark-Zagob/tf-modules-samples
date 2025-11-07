resource "aws_s3_bucket" "this" {
    bucket = var.bucket_name
    tags = merge(
        var.s3_tags, {
        Name = var.bucket_name
        ENV = var.env_deploy
        }
    )
}


resource "aws_s3_bucket_versioning" "this" {
    bucket = aws_s3_bucket.this.id
    versioning_configuration {
      status = var.bucket_versioning ? "Enabled" : "Disabled"
    }
}


resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  count = var.s3_encryption_enabled ? 1 : 0
  bucket = aws_s3_bucket.this.bucket
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket = aws_s3_bucket.this.id
  
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


data "aws_iam_policy_document" "vpc_access" {
  count = var.restrict_to_vpc ? 1 : 0

  statement {
    effect = "Deny"
    principals {
      type        = "*"
      identifiers = ["*"]
    }
    actions = [
      "s3:*"
    ]
    resources = [
      aws_s3_bucket.this.arn,
      "${aws_s3_bucket.this.arn}/*"
    ]
    condition {
      test     = "StringNotEquals"
      variable = "aws:SourceVpce"
      values   = var.vpc_endpoint_ids
    }
  }
}


resource "aws_s3_bucket_policy" "vpc_access" {
  count = var.restrict_to_vpc ? 1 : 0
  
  bucket = aws_s3_bucket.this.id
  policy = data.aws_iam_policy_document.vpc_access[0].json
}