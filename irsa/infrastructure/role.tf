resource "aws_iam_role" "irsa_read_only" {
  name = "${local.cluster_name}-irsa-read-only"

  assume_role_policy = data.aws_iam_policy_document.irsa_read_only.json
}

data "aws_iam_policy_document" "irsa_read_only" {
  statement {
    effect = "Allow"
    actions = [
      "sts:AssumeRoleWithWebIdentity"
    ]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.main.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${aws_iam_openid_connect_provider.main.url}:aud"

      values = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "${aws_iam_openid_connect_provider.main.url}:sub"

      values = ["system:serviceaccount:${local.namespace}:${local.service_account_name}"]
    }
  }
}

resource "aws_iam_role_policy_attachment" "irsa_read_only" {
  role       = aws_iam_role.irsa_read_only.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}
