#!/bin/bash
# Rendered from templates/user_data.sh.tpl via templatefile()
# Job: set the instance hostname to <project>-<env>-<instance-id>
# and make sure the SSM agent is installed and running (Ubuntu AMIs
# don't ship with it preinstalled, unlike Amazon Linux 2/2023).

set -e

PROJECT="${project}"
ENVIRONMENT="${env}"

TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $${TOKEN}" \
  http://169.254.169.254/latest/meta-data/instance-id)

NEW_HOSTNAME="$${PROJECT}-$${ENVIRONMENT}-$${INSTANCE_ID}"

hostnamectl set-hostname "$${NEW_HOSTNAME}"
if ! grep -q "$${NEW_HOSTNAME}" /etc/hosts; then
  echo "127.0.0.1 $${NEW_HOSTNAME}" >> /etc/hosts
fi

snap install amazon-ssm-agent --classic || echo "SSM agent already installed or unavailable"
systemctl enable snap.amazon-ssm-agent.amazon-ssm-agent.service || true
systemctl restart snap.amazon-ssm-agent.amazon-ssm-agent.service || true
