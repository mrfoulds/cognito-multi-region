data "aws_iam_policy_document" "kms_primary" {
  statement {
    sid    = "EnableIamUserPermissions"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }

    actions   = ["kms:*"]
    resources = ["*"]
  }

  # Intentionally broad for PoC.
  statement {
    sid    = "AllowCognitoIdpUseForPoc"
    effect = "Allow"

    principals {
      type = "Service"
      identifiers = [
        "cognito-idp.amazonaws.com",
        "identitystore.amazonaws.com"
      ]
    }

    actions = [
      "kms:Decrypt",
      "kms:DescribeKey",
      "kms:Encrypt",
      "kms:GenerateDataKey",
      "kms:GenerateDataKeyWithoutPlaintext",
      "kms:ReEncryptFrom",
      "kms:ReEncryptTo"
    ]

    resources = ["*"]
  }
}

resource "aws_kms_key" "cognito_primary" {
  provider = aws.euw2

  description             = "${var.service} Cognito MRR multi-region key"
  deletion_window_in_days = 7
  enable_key_rotation     = true
  multi_region            = true
  policy                  = data.aws_iam_policy_document.kms_primary.json

  tags = local.common_tags
}

resource "aws_kms_alias" "cognito_primary" {
  provider = aws.euw2

  name          = "alias/${var.service}-cognito-mrr"
  target_key_id = aws_kms_key.cognito_primary.key_id
}

resource "aws_kms_replica_key" "cognito_secondary" {
  provider = aws.euw1

  description             = "${var.service} Cognito MRR replica key"
  deletion_window_in_days = 7
  primary_key_arn         = aws_kms_key.cognito_primary.arn
  policy                  = data.aws_iam_policy_document.kms_primary.json

  tags = local.common_tags
}

resource "aws_kms_alias" "cognito_secondary" {
  provider = aws.euw1

  name          = "alias/${var.service}-cognito-mrr"
  target_key_id = aws_kms_replica_key.cognito_secondary.key_id
}
