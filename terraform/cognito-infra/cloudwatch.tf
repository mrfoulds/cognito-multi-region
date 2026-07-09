# CloudWatch alarm that acts as a manual switch for the demo.
# Put metric value 1 for healthy, 0 for unhealthy.
resource "aws_cloudwatch_metric_alarm" "primary_auth_unhealthy" {
  provider = aws.euw2

  alarm_name          = "${var.service}-primary-auth-unhealthy"
  alarm_description   = "Manual demo switch for Cognito primary auth health. Value below 1 is unhealthy."
  namespace           = var.health_metric_namespace
  metric_name         = var.health_metric_name
  statistic           = "Average"
  period              = 60
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 1
  comparison_operator = "LessThanThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    Service = var.service
  }

  tags = local.common_tags
}

resource "aws_route53_health_check" "primary_auth" {
  provider = aws.euw2

  type                            = "CLOUDWATCH_METRIC"
  cloudwatch_alarm_name           = aws_cloudwatch_metric_alarm.primary_auth_unhealthy.alarm_name
  cloudwatch_alarm_region         = var.primary_region
  insufficient_data_health_status = "Healthy"

  tags = merge(local.common_tags, {
    Name = "${var.service}-primary-auth-health"
  })
}
