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

  roles = {
    "PaymentsDeveloper" = {
      cluster_policies_arns = []
      kubernetes_groups     = ["payments-team"]
    }
    "SecurityAuditor" = {
      cluster_policies_arns = ["arn:aws:eks::aws:cluster-access-policy/AmazonEKSViewPolicy"]
      kubernetes_groups     = []
    }
    "GitHubActionsDeploy" = {
      cluster_policies_arns = ["arn:aws:eks::aws:cluster-access-policy/AmazonEKSAdminPolicy"]
      kubernetes_groups     = []
    }
    "FullAdministrator" = {
      cluster_policies_arns = ["arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"]
      kubernetes_groups     = []
    }
  }

  policy_associations = merge([
    for name, config in local.roles : {
      for policy in config.cluster_policies_arns :
      "${name}:${policy}" => {
        role_arn   = aws_iam_role.all[name].arn
        policy_arn = policy
      }
    }
  ]...)

  namespace = "access-entry-rbac-payment"
  deployment_name = "access-entry-aws-cli"
}
