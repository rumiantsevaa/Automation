variable "namespace" {
  type = string
}

variable "name" {
  type    = string
  default = "laravel-app"
}

variable "app_image" {
  description = "Image built from the Laravel starter's own Dockerfile (php-fpm entrypoint). Must be reachable by the cluster (loaded into minikube, or pushed to a registry)."
  type        = string
}

variable "nginx_image" {
  type    = string
  default = "nginx:1.27-alpine"
}

variable "replicas" {
  type    = number
  default = 1
}

variable "php_fpm_port" {
  type    = number
  default = 9000
}

variable "http_port" {
  type    = number
  default = 80
}

variable "nginx_client_max_body_size" {
  type    = string
  default = "20m"
}

variable "env" {
  description = "Non-secret environment variables for the app container (APP_ENV, DB_HOST, REDIS_HOST, etc.)."
  type        = map(string)
  default     = {}
}

variable "secret_env" {
  description = "Secret environment variables for the app container (APP_KEY, DB_PASSWORD, etc.)."
  type        = map(string)
  default     = {}
  sensitive   = true
}

variable "service_type" {
  type    = string
  default = "ClusterIP"
}

variable "node_port" {
  description = "Only used when service_type = NodePort. Must be in the 30000-32767 range."
  type        = number
  default     = null
}

variable "service_port" {
  type    = number
  default = 80
}

variable "app_resources" {
  type = object({
    requests_cpu    = optional(string, "100m")
    requests_memory = optional(string, "256Mi")
    limits_cpu      = optional(string, "500m")
    limits_memory   = optional(string, "512Mi")
  })
  default = {}
}

variable "nginx_resources" {
  type = object({
    requests_cpu    = optional(string, "25m")
    requests_memory = optional(string, "32Mi")
    limits_cpu      = optional(string, "150m")
    limits_memory   = optional(string, "128Mi")
  })
  default = {}
}

variable "run_migrations" {
  description = "If true, creates a one-off Job that runs `php artisan migrate --force` using app_image."
  type        = bool
  default     = false
}
