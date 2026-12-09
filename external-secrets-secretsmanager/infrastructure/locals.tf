locals {
  cluster_name = "eks"
  account_id   = data.aws_caller_identity.current.account_id

  tags = {
    Name        = local.cluster_name
    ClusterName = local.cluster_name
    Repository  = var.project
    ManagedBy   = "Terraform"
    Stage       = var.stage
  }

  aws_secret_manager_name = "${local.cluster_name}/${var.stage}/testing-secret.password"

  iam_reader_policy_name = "${local.cluster_name}-${var.stage}-read"
  iam_role_name          = "${local.cluster_name}-${var.stage}-read"

  k8s_namespace                 = "external-secrets-sm"
  k8s_service_account_name      = "external-secrets-sm"
  k8s_cluster_secret_store_name = "global-external-secrets-sm"
}
