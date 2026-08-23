output "namespace" {
  value = kubernetes_namespace.this.metadata[0].name
}

output "app_service" {
  value = module.laravel_app.service_name
}

output "app_node_port" {
  value = module.laravel_app.node_port
}

output "mysql_service" {
  value = module.mysql.service_name
}

output "redis_service" {
  value = module.redis.service_name
}
