resource "aws_eks_addon" "eks-pod-identity-agent" {
  cluster_name                = data.aws_eks_cluster.current.name
  addon_name                  = "eks-pod-identity-agent"
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"
}
