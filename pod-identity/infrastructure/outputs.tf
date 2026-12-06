output "cluster_creator_set_context" {
  value = "aws eks update-kubeconfig --name ${local.cluster_name}"
}
