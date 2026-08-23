variable "namespace" {
  type = string
}

variable "name" {
  type    = string
  default = "mysql"
}

variable "image" {
  type    = string
  default = "mysql:8.0"
}

variable "database" {
  type = string
}

variable "user" {
  type = string
}

variable "user_password" {
  type      = string
  sensitive = true
}

variable "root_password" {
  type      = string
  sensitive = true
}

variable "storage_size" {
  type    = string
  default = "2Gi"
}

variable "storage_class" {
  description = "Leave null to use the cluster's default StorageClass (minikube provisions one automatically)."
  type        = string
  default     = null
}

variable "port" {
  type    = number
  default = 3306
}

variable "resources" {
  type = object({
    requests_cpu    = optional(string, "100m")
    requests_memory = optional(string, "256Mi")
    limits_cpu      = optional(string, "500m")
    limits_memory   = optional(string, "512Mi")
  })
  default = {}
}
