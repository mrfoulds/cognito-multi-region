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

variable "app_subdomain" {
  description = "Subdomain for the optional static HTML demo page."
  type        = string
  default     = "app-demo"
}

variable "tags" {
  description = "Additional tags."
  type        = map(string)
  default     = {}
}
