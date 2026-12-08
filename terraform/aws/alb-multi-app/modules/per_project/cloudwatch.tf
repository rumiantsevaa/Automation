# =============================================
# Dashboard for this EC2 instance
# =============================================

resource "aws_cloudwatch_dashboard" "ec2" {
  dashboard_name = "${local.prefix}-ec2"

  dashboard_body = templatefile("${path.module}/templates/cw_dashboard.json.tpl", {
    instance_name = var.name
    region        = var.region
    instance_id   = aws_instance.this.id
  })
}
