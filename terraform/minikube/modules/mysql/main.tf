resource "kubernetes_secret" "mysql" {
  metadata {
    name      = "${var.name}-credentials"
    namespace = var.namespace
  }

  data = {
    MYSQL_ROOT_PASSWORD = var.root_password
    MYSQL_DATABASE      = var.database
    MYSQL_USER          = var.user
    MYSQL_PASSWORD      = var.user_password
  }
}

resource "kubernetes_persistent_volume_claim" "mysql" {
  metadata {
    name      = "${var.name}-data"
    namespace = var.namespace
  }

  spec {
    access_modes       = ["ReadWriteOnce"]
    storage_class_name = var.storage_class

    resources {
      requests = {
        storage = var.storage_size
      }
    }
  }
}

resource "kubernetes_deployment" "mysql" {
  metadata {
    name      = var.name
    namespace = var.namespace
    labels    = { app = var.name }
  }

  spec {
    replicas = 1

    selector {
      match_labels = { app = var.name }
    }

    strategy {
      type = "Recreate" # single ReadWriteOnce volume, avoid two pods fighting over it
    }

    template {
      metadata {
        labels = { app = var.name }
      }

      spec {
        container {
          name  = var.name
          image = var.image

          port {
            container_port = var.port
          }

          env_from {
            secret_ref {
              name = kubernetes_secret.mysql.metadata[0].name
            }
          }

          volume_mount {
            name       = "data"
            mount_path = "/var/lib/mysql"
          }

          resources {
            requests = {
              cpu    = var.resources.requests_cpu
              memory = var.resources.requests_memory
            }
            limits = {
              cpu    = var.resources.limits_cpu
              memory = var.resources.limits_memory
            }
          }
        }

        volume {
          name = "data"
          persistent_volume_claim {
            claim_name = kubernetes_persistent_volume_claim.mysql.metadata[0].name
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "mysql" {
  metadata {
    name      = var.name
    namespace = var.namespace
  }

  spec {
    selector = { app = var.name }

    port {
      port        = var.port
      target_port = var.port
    }
  }
}
