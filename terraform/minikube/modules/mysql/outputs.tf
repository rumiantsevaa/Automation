output "service_name" {
  value = kubernetes_service.mysql.metadata[0].name
}

output "host" {
  description = "In-cluster DNS name (short form, resolves within the same namespace)."
  value       = kubernetes_service.mysql.metadata[0].name
}

output "port" {
  value = var.port
}
