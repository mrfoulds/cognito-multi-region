variable "service" {
  description = "Short project name used in resource names."
  type        = string
  default     = "cognito-mrr-demo"
}

variable "environment" {
  description = "Environment tag."
  type        = string
  default     = "sandbox"
}

variable "primary_region" {
  description = "Primary Cognito user pool Region."
  type        = string
  default     = "eu-west-2"
}

variable "secondary_region" {
  description = "Secondary Cognito replica Region to create manually after apply."
  type        = string
  default     = "eu-west-1"
}

variable "root_domain" {
  description = "Existing Route 53 hosted zone name, for example lhv.com."
  type        = string
  default     = "sandbox.lhv.com"
}

variable "auth_subdomain" {
  description = "Subdomain for the Cognito custom auth domain."
  type        = string
  default     = "auth-demo"
}

variable "app_subdomain" {
  description = "Subdomain for the optional static HTML demo page."
  type        = string
  default     = "app-demo"
}

variable "create_static_site" {
  description = "Whether to create an S3 and CloudFront static site for the demo page."
  type        = bool
  default     = true
}

variable "localhost_callback_url" {
  description = "Callback/logout URL for running the static page locally."
  type        = string
  default     = "http://localhost:8000/cognito-mrr-static-demo.html"
}

variable "enable_self_signup" {
  description = "Allow users to self-register in the primary pool. Useful for demonstrating degraded failover behaviour."
  type        = bool
  default     = true
}

variable "temporary_password_validity_days" {
  description = "Temporary password validity for admin-created demo users."
  type        = number
  default     = 7
}

variable "health_metric_namespace" {
  description = "CloudWatch namespace for the controllable primary auth health metric."
  type        = string
  default     = "CognitoMRRDemo"
}

variable "health_metric_name" {
  description = "CloudWatch metric name used to drive the Route 53 health check. 1 means healthy, 0 means unhealthy."
  type        = string
  default     = "PrimaryAuthHealthy"
}

variable "tags" {
  description = "Additional tags."
  type        = map(string)
  default     = {}
}
