#!/bin/bash
set -e

TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id 2>/dev/null || echo unknown)

apt-get update -qq >/dev/null 2>&1 || true

SIMULATED_UPGRADE=$(apt-get -s dist-upgrade 2>/dev/null || true)
SECURITY_PACKAGES=$(echo "$SIMULATED_UPGRADE" | grep -i -- '-security' | awk '{print $2}' | sort -u)
PACKAGE_COUNT=$(echo "$SECURITY_PACKAGES" | grep -c . || true)
PACKAGE_JSON=$(echo "$SECURITY_PACKAGES" | awk 'NF' | sed 's/.*/"&"/' | paste -sd, -)

echo "{\"instance_id\": \"$INSTANCE_ID\", \"pending_security_packages\": [$PACKAGE_JSON], \"count\": $PACKAGE_COUNT}"
