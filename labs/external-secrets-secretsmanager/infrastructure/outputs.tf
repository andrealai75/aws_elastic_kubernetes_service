output "update_kubeconfig_command" {
  value = "aws eks update-kubeconfig --name ${local.cluster_name}"
}

output "get_secret_command" {
  value = "kubectl get secret testing-secret -n external-secrets-sm  -o jsonpath='{.data.password}' | base64 --decode"
}
