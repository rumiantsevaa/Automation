#!/bin/bash
set -euo pipefail

INSTANCE_ID="${instance_id}"
REGION="${region}"

# Terraform injects the base64 string here at render time
CW_CONFIG_B64="${cw_config_b64}"

# ── Wait for SSM Online ────────────────────────────────────────────
echo "[1/4] Waiting for SSM Agent on $${INSTANCE_ID}..."

for i in $(seq 1 40); do
  STATUS=$(aws ssm describe-instance-information \
    --region "$${REGION}" \
    --filters "Key=InstanceIds,Values=$${INSTANCE_ID}" \
    --query "InstanceInformationList[0].PingStatus" \
    --output text 2>/dev/null || echo "None")
  echo "  attempt $${i}/40: $${STATUS}"
  [ "$${STATUS}" = "Online" ] && break
  [ "$${i}" -eq 40 ] && echo "Timeout waiting for SSM" && exit 1
  sleep 15
done

run_cmd() {
  local DESC="$1" DOC="$2" PARAMS="$3"
  for attempt in 1 2 3; do
    echo "[$${DESC}] attempt $${attempt}/3..."
    CMD_ID=$(aws ssm send-command \
      --region "$${REGION}" \
      --document-name "$${DOC}" \
      --parameters "$${PARAMS}" \
      --targets "[{\"Key\":\"InstanceIds\",\"Values\":[\"$${INSTANCE_ID}\"]}]" \
      --query "Command.CommandId" --output text)
    aws ssm wait command-executed \
      --region "$${REGION}" --command-id "$${CMD_ID}" --instance-id "$${INSTANCE_ID}" 2>/dev/null || true
    RESULT=$(aws ssm get-command-invocation \
      --region "$${REGION}" --command-id "$${CMD_ID}" --instance-id "$${INSTANCE_ID}" \
      --query "StatusDetails" --output text)
    echo "[$${DESC}] $${RESULT}"
    [ "$${RESULT}" = "Success" ] && return 0
    [ "$${attempt}" -lt 3 ] && sleep 20
  done
  aws ssm get-command-invocation \
    --region "$${REGION}" --command-id "$${CMD_ID}" --instance-id "$${INSTANCE_ID}" \
    --query "StandardErrorContent" --output text 2>/dev/null || true
  exit 1
}

# ── Step 1: Install ────────────────────────────────────────────────
echo "[2/4] Installing CloudWatch Agent..."
run_cmd "Install" "AWS-ConfigureAWSPackage" \
  '{"action":["Install"],"name":["AmazonCloudWatchAgent"]}'

# ── Step 2: Write config ───────────────────────────────────────────
echo "[3/4] Writing config..."
run_cmd "Config" "AWS-RunShellScript" \
  "{\"commands\":[
    \"mkdir -p /opt/aws/amazon-cloudwatch-agent/etc\",
    \"echo '${cw_config_b64}' | base64 -d > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json\"
  ]}"

# ── Step 3: Start + enable ─────────────────────────────────────────
echo "[4/4] Starting agent..."
run_cmd "Start" "AWS-RunShellScript" \
  '{"commands":[
    "/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a fetch-config -m ec2 -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json -s",
    "systemctl enable amazon-cloudwatch-agent"
  ]}'

echo "Done."