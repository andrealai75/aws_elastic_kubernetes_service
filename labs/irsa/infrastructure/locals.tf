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

  oidc_provider_url = data.aws_eks_cluster.current.identity[0].oidc[0].issuer

  namespace = "irsa-example"
  service_account_name = "irsa-service-account"
}
