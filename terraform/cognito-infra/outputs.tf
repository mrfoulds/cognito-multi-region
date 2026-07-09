output "primary_region" {
  value = var.primary_region
}

output "secondary_region_manual_replica" {
  value = var.secondary_region
}

output "user_pool_id" {
  value = aws_cognito_user_pool.primary.id
}

output "user_pool_arn" {
  value = aws_cognito_user_pool.primary.arn
}

output "app_client_id" {
  value = aws_cognito_user_pool_client.static_demo.id
}

output "auth_domain" {
  value = "https://${local.auth_domain}"
}

output "auth_domain_dns_record" {
  value = aws_route53_record.auth_domain.fqdn
}

output "kms_primary_key_arn" {
  value = aws_kms_key.cognito_primary.arn
}

output "kms_secondary_replica_key_arn" {
  value = aws_kms_replica_key.cognito_secondary.arn
}

output "route53_health_check_id" {
  value = aws_route53_health_check.primary_auth.id
}

output "cloudwatch_health_metric_command_healthy" {
  value = "aws cloudwatch put-metric-data --region ${var.primary_region} --namespace ${var.health_metric_namespace} --metric-name ${var.health_metric_name} --dimensions Service=${var.service} --value 1"
}

output "cloudwatch_health_metric_command_unhealthy" {
  value = "aws cloudwatch put-metric-data --region ${var.primary_region} --namespace ${var.health_metric_namespace} --metric-name ${var.health_metric_name} --dimensions Service=${var.service} --value 0"
}

output "localhost_callback_url" {
  value = var.localhost_callback_url
}

output "manual_next_steps" {
  value = [
    "In Cognito console, confirm the user pool is on Essentials or Plus if user_pool_tier is not managed by your provider.",
    "Enable customer-managed multi-region KMS encryption for the user pool using the primary KMS key output.",
    "Switch the user pool to a multi-region OIDC issuer if prompted by Cognito MRR setup.",
    "Create a replica user pool in ${var.secondary_region} from the Cognito Multi-Region replication page.",
    "Review replica regional settings, then activate the replica.",
    "Edit the Cognito custom domain and enable multi-region failover with Route 53 health check ID ${aws_route53_health_check.primary_auth.id} and secondary Region ${var.secondary_region}.",
    "Create and confirm a test user in the primary user pool."
  ]
}


