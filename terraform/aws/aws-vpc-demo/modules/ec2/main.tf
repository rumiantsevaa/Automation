# Public instance: nginx reverse proxy in a public subnet
resource "aws_instance" "main_ec2_public" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = var.public_subnet_id
  vpc_security_group_ids      = [var.public_sg_id]
  associate_public_ip_address = true
  key_name                    = var.key_name

  user_data = templatefile("${path.module}/user_data_proxy.sh.tpl", {
    backend_private_ip = aws_instance.main_ec2_private.private_ip
  })

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
    encrypted   = true

    tags = {
      Name = "${var.project_name}-${var.env}-ec2-public-ebs-root-vol"
    }
  }

  tags = {
    Name = "${var.project_name}-${var.env}-ec2-public"
  }
}

# ----------------------------------------------------------------------------
# Private instance: nginx serving a static page (stand-in for an app server)
resource "aws_instance" "main_ec2_private" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = var.private_subnet_id
  vpc_security_group_ids      = [var.private_sg_id]
  associate_public_ip_address = false
  key_name                    = var.key_name
  user_data                   = file("${path.module}/user_data.sh")

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
    encrypted   = true

    tags = {
      Name = "${var.project_name}-${var.env}-ec2-private-ebs-root-vol"
    }
  }

  tags = {
    Name = "${var.project_name}-${var.env}-ec2-private"
  }
}
