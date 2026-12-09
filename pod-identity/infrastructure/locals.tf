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

  namespace = "pod-identity-example"
  service_account_name = "pod-identity-sa"
  deployment_name = "pod-identity-test"
}
