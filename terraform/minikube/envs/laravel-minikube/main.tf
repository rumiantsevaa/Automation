resource "kubernetes_namespace" "this" {
  metadata {
    name = var.namespace
    labels = {
      managed-by = "terraform"
      showcase   = "laravel-minikube"
    }
  }
}

module "mysql" {
  source = "../../modules/mysql"

  namespace     = kubernetes_namespace.this.metadata[0].name
  database      = var.mysql_database
  user          = var.mysql_user
  user_password = var.mysql_user_password
  root_password = var.mysql_root_password
  storage_size  = var.mysql_storage_size
}

module "redis" {
  source = "../../modules/redis"

  namespace = kubernetes_namespace.this.metadata[0].name
  password  = var.redis_password
}

module "laravel_app" {
  source = "../../modules/laravel-app"

  namespace     = kubernetes_namespace.this.metadata[0].name
  app_image     = var.app_image
  replicas      = var.app_replicas
  service_type  = var.app_service_type
  node_port     = var.app_node_port
  run_migrations = var.run_migrations

  # DB_HOST / REDIS_HOST come from the actual Service names Terraform created —
  # never hardcoded, so renaming a module's `name` var can't silently break the app.
  env = merge(var.app_env, {
    DB_HOST       = module.mysql.host
    DB_DATABASE   = var.mysql_database
    DB_USERNAME   = var.mysql_user
    REDIS_HOST    = module.redis.host
  })

  secret_env = {
    APP_KEY     = var.app_key
    DB_PASSWORD = var.mysql_user_password
    REDIS_PASSWORD = var.redis_password
  }
}
