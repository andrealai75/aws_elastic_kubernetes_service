resource "helm_release" "external_secrets" {
  name             = "external-secrets"
  repository       = "https://charts.external-secrets.io"
  chart            = "external-secrets"
  version          = "2.15.0"
  namespace        = local.k8s_namespace
  create_namespace = true
  wait             = true

  values = [
    yamlencode({
      serviceAccount = {
        create = false
        name   = local.k8s_service_account_name
      }
    })
  ]

  depends_on = [ kubernetes_manifest.eso_service_account, aws_eks_pod_identity_association.secretsmanager_read ]
}
