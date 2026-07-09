resource "aws_s3_bucket" "static_site" {
  provider = aws.euw2

  bucket = "${var.service}-${data.aws_caller_identity.current.account_id}-${var.primary_region}-static"

  tags = local.common_tags
}

resource "aws_s3_bucket_public_access_block" "static_site" {
  provider = aws.euw2

  bucket                  = aws_s3_bucket.static_site.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_cloudfront_origin_access_control" "static_site" {
  name                              = "${var.service}-static-oac"
  description                       = "OAC for ${var.service} static demo site"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# Bucket Policy and related policy document
resource "aws_s3_bucket_policy" "static_site" {
  provider = aws.euw2

  bucket = aws_s3_bucket.static_site.id
  policy = data.aws_iam_policy_document.static_site_bucket.json
}

data "aws_iam_policy_document" "static_site_bucket" {
  statement {
    sid    = "AllowCloudFrontRead"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.static_site.arn}/*"]

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.static_site.arn]
    }
  }
}

