resource "kubernetes_manifest" "eso_namespace" {
  manifest = yamldecode(data.template_file.eso_namespace.rendered)
}

data "template_file" "eso_namespace" {
  template = file("${path.module}/data/k8s/namespace.yaml.tftpl")

  vars = {
    name = local.k8s_namespace
  }
}

resource "kubernetes_manifest" "eso_service_account" {
  manifest = yamldecode(data.template_file.eso_service_account.rendered)

  depends_on = [ kubernetes_manifest.eso_namespace ]
}

data "template_file" "eso_service_account" {
  template = file("${path.module}/data/k8s/service_account.yaml.tftpl")

  vars = {
    namespace            = local.k8s_namespace
    service_account_name = local.k8s_service_account_name
  }
}

resource "kubernetes_manifest" "eso_cluster_secret_store" {
  manifest = yamldecode(data.template_file.eso_cluster_secret_store.rendered)

  depends_on = [helm_release.external_secrets]
}

data "template_file" "eso_cluster_secret_store" {
  template = file("${path.module}/data/k8s/global_cluster_secret_store.yaml.tftpl")

  vars = {
    name       = local.k8s_cluster_secret_store_name
    aws_region = var.aws_region
  }
}

resource "kubernetes_manifest" "eso_external_secret" {
  manifest = yamldecode(data.template_file.eso_external_secret.rendered)

  depends_on = [kubernetes_manifest.eso_cluster_secret_store]
}

data "template_file" "eso_external_secret" {
  template = file("${path.module}/data/k8s/external_secret.yaml.tftpl")

  vars = {
    cluster_secret_store_name = local.k8s_cluster_secret_store_name
    aws_secrets_manager_name = local.aws_secret_manager_name
  }
}
