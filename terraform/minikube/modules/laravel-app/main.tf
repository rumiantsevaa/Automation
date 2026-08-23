resource "kubernetes_config_map" "env" {
  metadata {
    name      = "${var.name}-env"
    namespace = var.namespace
  }
  data = var.env
}

resource "kubernetes_secret" "env" {
  metadata {
    name      = "${var.name}-secret"
    namespace = var.namespace
  }
  data = var.secret_env
}

resource "kubernetes_config_map" "nginx" {
  metadata {
    name      = "${var.name}-nginx-conf"
    namespace = var.namespace
  }

  data = {
    "default.conf" = templatefile(
      "${path.module}/templates/nginx.conf.tftpl",
      {
        http_port             = var.http_port
        php_fpm_port          = var.php_fpm_port
        client_max_body_size  = var.nginx_client_max_body_size
      }
    )
  }
}

resource "kubernetes_deployment" "app" {
  metadata {
    name      = var.name
    namespace = var.namespace
    labels    = { app = var.name }
  }

  spec {
    replicas = var.replicas

    selector {
      match_labels = { app = var.name }
    }

    template {
      metadata {
        labels = { app = var.name }
      }

      spec {
        # Laravel's own image already contains the built app (vendor/, public/, etc.).
        # We copy it into a shared emptyDir once at pod start so both the php-fpm
        # container and the plain nginx container can see the same files —
        # no custom nginx image needs to be built.
        init_container {
          name  = "copy-app-code"
          image = var.app_image
          # Also seed a .env from .env.example if the image doesn't already
          # bake one in (the starter normally expects .env to be bind-mounted
          # by docker-compose at runtime, so it's usually not in the image).
          # Real config still comes from env vars injected below — Laravel
          # prefers those over .env — this just keeps anything that shells
          # out and greps/reads .env directly from breaking.
          command = ["sh", "-c", "cp -a /var/www/html/. /shared/ && [ -f /shared/.env ] || cp /shared/.env.example /shared/.env 2>/dev/null || true"]

          volume_mount {
            name       = "app-code"
            mount_path = "/shared"
          }
        }

        container {
          name  = "php-fpm"
          image = var.app_image

          # Bypass the image's own docker-entrypoint.sh (it's written for the
          # docker-compose workflow and expects things like a real .env file
          # and interactive DB waits). We drive config entirely through env
          # vars/secrets below and run php-fpm directly.
          command = ["php-fpm", "-F"]

          port {
            name           = "fpm"
            container_port = var.php_fpm_port
          }

          env_from {
            config_map_ref {
              name = kubernetes_config_map.env.metadata[0].name
            }
          }

          env_from {
            secret_ref {
              name = kubernetes_secret.env.metadata[0].name
            }
          }

          volume_mount {
            name       = "app-code"
            mount_path = "/var/www/html"
          }

          resources {
            requests = {
              cpu    = var.app_resources.requests_cpu
              memory = var.app_resources.requests_memory
            }
            limits = {
              cpu    = var.app_resources.limits_cpu
              memory = var.app_resources.limits_memory
            }
          }
        }

        container {
          name  = "nginx"
          image = var.nginx_image

          port {
            name           = "http"
            container_port = var.http_port
          }

          volume_mount {
            name       = "app-code"
            mount_path = "/var/www/html"
            read_only  = true
          }

          volume_mount {
            name       = "nginx-conf"
            mount_path = "/etc/nginx/conf.d/default.conf"
            sub_path   = "default.conf"
          }

          resources {
            requests = {
              cpu    = var.nginx_resources.requests_cpu
              memory = var.nginx_resources.requests_memory
            }
            limits = {
              cpu    = var.nginx_resources.limits_cpu
              memory = var.nginx_resources.limits_memory
            }
          }
        }

        volume {
          name = "app-code"
          empty_dir {}
        }

        volume {
          name = "nginx-conf"
          config_map {
            name = kubernetes_config_map.nginx.metadata[0].name
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "app" {
  metadata {
    name      = var.name
    namespace = var.namespace
  }

  spec {
    selector = { app = var.name }
    type     = var.service_type

    port {
      port        = var.service_port
      target_port = var.http_port
      node_port   = var.service_type == "NodePort" ? var.node_port : null
    }
  }
}

# Optional one-off migration job. Kubernetes will retry it (up to backoff_limit)
# if the DB isn't ready yet on the very first apply.
resource "kubernetes_job" "migrate" {
  count = var.run_migrations ? 1 : 0

  metadata {
    name      = "${var.name}-migrate"
    namespace = var.namespace
  }

  spec {
    backoff_limit = 5

    template {
      metadata {
        labels = { app = "${var.name}-migrate" }
      }

      spec {
        restart_policy = "Never"

        # Wait until MySQL actually accepts TCP connections before running
        # migrations. On a fresh apply, the mysql pod can be Running while
        # the server inside is still initializing its datadir, so without
        # this the Job fails and burns through backoff_limit retries before
        # succeeding. Using php (already in the app image) instead of nc,
        # since the starter image doesn't install netcat.
        init_container {
          name    = "wait-for-mysql"
          image   = var.app_image
          command = ["php", "-r", <<-EOT
            $host = getenv('DB_HOST') ?: 'mysql';
            $port = (int) (getenv('DB_PORT') ?: 3306);
            for ($i = 0; $i < 60; $i++) {
              $conn = @fsockopen($host, $port, $errno, $errstr, 2);
              if ($conn) { fclose($conn); echo "mysql is up\n"; exit(0); }
              echo "waiting for mysql ($host:$port)...\n";
              sleep(2);
            }
            fwrite(STDERR, "timed out waiting for mysql\n");
            exit(1);
          EOT
          ]

          env_from {
            config_map_ref {
              name = kubernetes_config_map.env.metadata[0].name
            }
          }
        }

        container {
          name    = "migrate"
          image   = var.app_image
          command = ["php", "artisan", "migrate", "--force"]

          env_from {
            config_map_ref {
              name = kubernetes_config_map.env.metadata[0].name
            }
          }

          env_from {
            secret_ref {
              name = kubernetes_secret.env.metadata[0].name
            }
          }
        }
      }
    }
  }

  wait_for_completion = false
}
