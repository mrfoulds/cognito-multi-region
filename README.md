# Cognito MRR static demo Terraform PoC

This Terraform project provisions as much of a Cognito multi-region replication demo as the AWS provider can currently model safely:

- Primary Cognito User Pool
- Public app client for Hosted UI authorization-code + PKCE
- Custom Cognito auth domain
- ACM certificate in us-east-1 for the Cognito custom domain
- Route 53 alias record for the auth domain
- Multi-region KMS key and secondary replica key
- CloudWatch alarm and Route 53 health check to act as a controllable failover switch
- Optional S3 + CloudFront static hosting for the HTML demo page

It does not create the Cognito user pool replica or attach the MRR failover routing to the custom domain, because Terraform provider support for Cognito User Pool Multi-Regional Replication is not available yet.

## Usage - 1. Cognito Infrastructure
```bash
cd cognito-infra
terraform init
terraform plan
terraform apply
```

## Usage - 2. Static Web Page
### Cloudfront & S3 Hosting
```bash
cd static-website
terraform init
terraform plan
terraform apply
```

Copy HTML to S3:
```bash
aws s3 cp cognito-mrr-static-demo.html s3://$(terraform output -raw static_site_bucket_name)/cognito-mrr-static-demo.html
```

### Run the static HTML page locally:
```bash
python3 -m http.server 8000
```

Open:

```text
http://localhost:8000/cognito-mrr-static-demo.html
```

Use these values from Terraform outputs from Step 1 in the page:

- `auth_domain`
- `app_client_id`
- `localhost_callback_url`

## Manual console steps after Terraform apply

1. In Cognito, confirm the User Pool is on Essentials or Plus.
2. In Cognito MRR setup, select the multi-region KMS key created by Terraform.
3. Apply any Cognito-recommended KMS key policy additions if the console shows them.
4. Enable or confirm the multi-region OIDC issuer.
5. Create the secondary replica user pool in `secondary_region`.
6. Review per-region settings: email, SMS, Lambda triggers, tags, log export configuration, WAF.
7. Activate the secondary replica.
8. Edit the Cognito custom domain and enable multi-region failover.
9. Select the Route 53 health check ID from Terraform output.
10. Create a test user and complete first login before the group demo.

## Demo failover switch

### Set healthy:

```bash
aws cloudwatch put-metric-data \
  --region eu-west-2 \
  --namespace CognitoMRRDemo \
  --metric-data '[
    {
      "MetricName": "PrimaryAuthHealthy",
      "Dimensions": [
        {
          "Name": "Service",
          "Value": "cognito-mrr-demo"
        }
      ],
      "Value": 1,
      "Unit": "Count",
      "StorageResolution": 60
    }
  ]'
```

Then wait for the alarm to become OK:
```bash
aws cloudwatch describe-alarms \
  --region eu-west-2 \
  --alarm-names cognito-mrr-demo-primary-auth-unhealthy \
  --query "MetricAlarms[0].[StateValue,StateReason]" \
  --output table
```

Expected: `OK`

Check Route53:
```bash
aws route53 get-health-check-status \
  --health-check-id 71de8882-36f1-4cb2-b8be-427979eba0fc
```

Expected should contain: `Success`

### Set unhealthy:

```bash
aws cloudwatch put-metric-data \
  --region eu-west-2 \
  --namespace CognitoMRRDemo \
  --metric-data '[
    {
      "MetricName": "PrimaryAuthHealthy",
      "Dimensions": [
        {
          "Name": "Service",
          "Value": "cognito-mrr-demo"
        }
      ],
      "Value": 0,
      "Unit": "Count",
      "StorageResolution": 60
    }
  ]'
```

Check the CloudWatch alarm:
```bash
aws cloudwatch describe-alarms \
  --region eu-west-2 \
  --alarm-names cognito-mrr-demo-primary-auth-unhealthy \
  --query "MetricAlarms[0].[StateValue,StateReason]" \
  --output table
```

Expected: `ALARM`

Check Route53:
```bash
aws route53 get-health-check-status \
  --health-check-id 71de8882-36f1-4cb2-b8be-427979eba0fc
```

Expected should contain: `Failure` or `Unhealthy`

Wait for the CloudWatch alarm and Route 53 health check to change state before re-testing login.

