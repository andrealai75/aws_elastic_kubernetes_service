resource "kubernetes_namespace" "example" {
  metadata {
    name = local.namespace
  }
}

resource "kubernetes_service_account_v1" "example" {
  metadata {
    name      = local.service_account_name
    namespace = local.namespace
  }
}

resource "kubernetes_deployment_v1" "test" {
  metadata {
    name      = local.deployment_name
    namespace = local.namespace
    labels = {
      app = local.deployment_name
    }
  }

  spec {
    replicas = 1

    selector {
      match_labels = {
        app = local.deployment_name
      }
    }

    template {
      metadata {
        labels = {
          app = local.deployment_name
        }
      }

      spec {
        service_account_name = kubernetes_service_account_v1.example.metadata[0].name

        container {
          name    = "aws-cli"
          image   = "amazon/aws-cli"
          command = ["sleep", "infinity"]
        }
      }
    }
  }
}
