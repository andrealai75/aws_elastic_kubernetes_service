resource "kubernetes_namespace" "irsa_example" {
  metadata {
    name = local.namespace
  }
}

resource "kubernetes_service_account_v1" "irsa_example" {
  metadata {
    name      = local.service_account_name
    namespace = local.namespace

    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.irsa_read_only.arn
    }
  }
}

resource "kubernetes_deployment_v1" "irsa_test" {
  metadata {
    name      = "irsa-test"
    namespace = local.namespace
    labels = {
      app = "irsa-test"
    }
  }

  spec {
    replicas = 1

    selector {
      match_labels = {
        app = "irsa-test"
      }
    }

    template {
      metadata {
        labels = {
          app = "irsa-test"
        }
      }

      spec {
        service_account_name = kubernetes_service_account_v1.irsa_example.metadata[0].name

        container {
          name    = "aws-cli"
          image   = "amazon/aws-cli"
          command = ["sleep", "infinity"]
        }
      }
    }
  }
}
