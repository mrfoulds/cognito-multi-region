output "static_site_bucket_name" {
  value = aws_s3_bucket.static_site.bucket
}

output "static_site_url" {
  value = "https://${local.app_domain}/cognito-mrr-static-demo.html"
}

output "something" {
  value = aws_s3_bucket.static_site.arn
}