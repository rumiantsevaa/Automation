output "main_public_rt_id" {
  value       = aws_route_table.main_public_rt.id
  description = "Public Route Table ID"
}

output "main_private_rt_id" {
  value       = aws_route_table.main_private_rt.id
  description = "Private Route Table ID"
}
