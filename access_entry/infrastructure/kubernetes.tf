resource "kubernetes_namespace" "example" {
  metadata {
    name = local.namespace
  }
}

resource "kubernetes_role_binding_v1" "example" {
  metadata {
    name      = "payments-dev-admin"
    namespace = local.namespace
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "admin"
  }

  subject {
    kind      = "Group"
    name      = "payments-team"
    api_group = "rbac.authorization.k8s.io"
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
        container {
          name    = "aws-cli"
          image   = "amazon/aws-cli"
          command = ["sleep", "infinity"]
        }
      }
    }
  }
}
