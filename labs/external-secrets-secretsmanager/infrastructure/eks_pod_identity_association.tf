resource "aws_eks_pod_identity_association" "secretsmanager_read" {
  cluster_name    = data.aws_eks_cluster.current.name
  namespace       = local.k8s_namespace
  service_account = local.k8s_service_account_name
  role_arn        = aws_iam_role.secretsmanager_read.arn
}
