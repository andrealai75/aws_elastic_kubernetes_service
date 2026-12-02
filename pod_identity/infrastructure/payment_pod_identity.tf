resource "aws_eks_pod_identity_association" "payment_pod" {
  cluster_name    = data.aws_eks_cluster.current.name
  namespace       = "payments"
  service_account = "payments-sa"
  role_arn        = aws_iam_role.payment_pod.arn
}

resource "aws_iam_role" "payment_pod" {
  name = "${local.cluster_name}-payment-pod-identity"

  assume_role_policy = data.aws_iam_policy_document.payment_pod.json
}

data "aws_iam_policy_document" "payment_pod" {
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

resource "aws_iam_role_policy_attachment" "payment_pod_s3_read_only" {
  role       = aws_iam_role.payment_pod.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}
