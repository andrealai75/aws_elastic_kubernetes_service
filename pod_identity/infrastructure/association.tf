resource "aws_eks_pod_identity_association" "main" {
  cluster_name    = data.aws_eks_cluster.current.name
  namespace       = local.namespace
  service_account = local.service_account_name
  role_arn        = aws_iam_role.main.arn
}


