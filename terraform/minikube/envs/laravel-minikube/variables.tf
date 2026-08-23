variable "kubeconfig_path" {
  type    = string
  default = "~/.kube/config"
}

variable "kube_context" {
  type    = string
  default = "minikube"
}

variable "namespace" {
  type    = string
  default = "laravel-showcase"
}

# ---- app image ----
variable "app_image" {
  description = "Image built from the starter's own Dockerfile, loaded into minikube (see README)."
  type        = string
}

variable "app_replicas" {
  type    = number
  default = 1
}

variable "app_service_type" {
  type    = string
  default = "NodePort"
}

variable "app_node_port" {
  type    = number
  default = 30080
}

variable "run_migrations" {
  type    = bool
  default = true
}

# ---- laravel app env (non-secret) ----
variable "app_env" {
  type = map(string)
  default = {
    APP_ENV        = "local"
    APP_DEBUG      = "true"
    APP_URL        = "http://localhost:8080"
    LOG_CHANNEL    = "stderr"
    DB_CONNECTION  = "mysql"
    DB_PORT        = "3306"
    # The starter image doesn't ship the phpredis extension and doesn't
    # require predis/predis either, so REDIS_CLIENT=phpredis (Laravel's
    # default) throws "Class Redis not found". Redis is still deployed
    # by the redis module, but nothing in the app actually needs it with
    # these drivers, so we don't force it as cache/session/queue backend.
    CACHE_DRIVER   = "file"
    SESSION_DRIVER = "file"
    QUEUE_CONNECTION = "sync"
    REDIS_PORT     = "6379"
  }
}

# ---- laravel app secrets ----
variable "app_key" {
  description = "Laravel APP_KEY. Generate locally with `php artisan key:generate --show` and paste the base64:... value here."
  type        = string
  sensitive   = true
}

# ---- mysql ----
variable "mysql_database" {
  type    = string
  default = "laravel"
}

variable "mysql_user" {
  type    = string
  default = "laravel"
}

variable "mysql_user_password" {
  type      = string
  sensitive = true
}

variable "mysql_root_password" {
  type      = string
  sensitive = true
}

variable "mysql_storage_size" {
  type    = string
  default = "2Gi"
}

# ---- redis ----
variable "redis_password" {
  type      = string
  default   = ""
  sensitive = true
}
