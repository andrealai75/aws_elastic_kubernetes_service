resource "aws_iam_role" "secretsmanager_read" {
  name = local.iam_role_name

  assume_role_policy = data.aws_iam_policy_document.trust.json
}

resource "aws_iam_role_policy_attachment" "secretsmanager_read" {
  role       = aws_iam_role.secretsmanager_read.name
  policy_arn = aws_iam_policy.secretsmanager_read.arn
}
