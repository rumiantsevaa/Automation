output "service_name" {
  value = kubernetes_service.app.metadata[0].name
}

output "node_port" {
  value = var.service_type == "NodePort" ? var.node_port : null
}
