variable "namespace" {
  type = string
}

variable "name" {
  type    = string
  default = "redis"
}

variable "image" {
  type    = string
  default = "redis:7-alpine"
}

variable "port" {
  type    = number
  default = 6379
}

variable "password" {
  description = "Leave empty string to run without auth (fine for a local showcase)."
  type        = string
  default     = ""
  sensitive   = true
}

variable "resources" {
  type = object({
    requests_cpu    = optional(string, "50m")
    requests_memory = optional(string, "64Mi")
    limits_cpu      = optional(string, "200m")
    limits_memory   = optional(string, "128Mi")
  })
  default = {}
}
