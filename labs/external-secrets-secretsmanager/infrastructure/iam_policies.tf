data "aws_iam_policy_document" "trust" {
  statement {
    effect = "Allow"
    actions = [
      "sts:AssumeRole",
      "sts:TagSession"
    ]

    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"

      values = [data.aws_caller_identity.current.account_id]
    }

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"

      values = [data.aws_eks_cluster.current.arn]
    }
  }
}

data "aws_iam_policy_document" "secretsmanager_read" {
  statement {
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue"
    ]
    resources = [aws_secretsmanager_secret.main.arn]
  }
}

resource "aws_iam_policy" "secretsmanager_read" {
  name        = local.iam_reader_policy_name
  description = "Allow Reading the Secret Manager value"
  policy      = data.aws_iam_policy_document.secretsmanager_read.json
}
