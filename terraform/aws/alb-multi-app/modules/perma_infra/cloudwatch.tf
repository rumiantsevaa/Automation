# =============================================
# Dashboard for ALB (shared, traffic-level only;
# per-target breakdowns live in the per_project module)
# =============================================
resource "aws_cloudwatch_dashboard" "alb" {
  dashboard_name = "${local.common_prefix}-alb"
  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 24
        height = 8
        properties = {
          title  = "ALB — RequestCount"
          region = var.region
          metrics = [
            ["AWS/ApplicationELB", "RequestCount", "LoadBalancer", aws_lb.this.arn_suffix, { stat = "Average", period = 60 }]
          ]
          period = 60
          stat   = "Average"
          view   = "timeSeries"
        }
      }
    ]
  })
}