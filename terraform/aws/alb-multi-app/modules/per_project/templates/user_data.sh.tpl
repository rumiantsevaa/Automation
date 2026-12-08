#!/bin/bash
# ===================================================
# Hostname setup for Ubuntu 24.04
# ===================================================

echo "=== Starting setup on Ubuntu ==="

# Set hostname if provided
if [ -n "${hostname}" ]; then
  echo "Setting hostname to ${hostname}"
  hostnamectl set-hostname "${hostname}"
  echo "${hostname}" > /etc/hostname
  if ! grep -q "127.0.0.1[[:space:]]*${hostname}" /etc/hosts; then
    echo "127.0.0.1 ${hostname}" >> /etc/hosts
  fi
fi
