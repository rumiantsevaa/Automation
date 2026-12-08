resource "aws_instance" "this" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [aws_security_group.ec2.id]
  # EC2 IAM profile (S3 + CloudWatch + SSM + SES)
  iam_instance_profile = aws_iam_instance_profile.ec2_s3.name
  # Hostname Config
  user_data = templatefile("${path.module}/templates/user_data.sh.tpl", {
    hostname = local.prefix
  })

  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = "gp3"
    delete_on_termination = true
  }

  lifecycle {
    ignore_changes = [user_data]
  }

  tags = {
    Name = coalesce(var.instance_name, local.prefix)
  }
}

resource "null_resource" "install_cw_agent" {
  triggers = { instance_id = aws_instance.this.id }

  provisioner "local-exec" {
    interpreter = ["/bin/bash", "-c"]
    command = templatefile("${path.module}/templates/install_cw_agent_command.sh.tpl", {
      region      = var.region
      instance_id = aws_instance.this.id
      cw_config_b64 = base64encode(templatefile("${path.module}/templates/cw_metrics.json.tpl", {
        region = var.region
      }))
    })
  }
}
