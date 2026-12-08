#!/bin/bash
set -eux

echo "Waiting for internet..."
for i in {1..36}; do
  if ping -c 1 -W 5 8.8.8.8 &>/dev/null; then
    echo "Internet is ready!"
    break
  fi
  echo "Still no internet... retry $i/36"
  sleep 5
done

# Update and upgrade system
apt-get update -y
apt-get upgrade -y

# Install telnet and nginx
apt-get install -y telnet nginx

# Enable nginx
systemctl enable nginx
systemctl start nginx

# Create website content
cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html>
<head>
    <title>example.com</title>
</head>
<body>
    <h1>example.com is working</h1>
    <p>Deployed via Terraform user_data</p>
</body>
</html>
EOF

# Configure nginx server block
cat > /etc/nginx/sites-available/example.com <<EOF
server {
    listen 80;
    server_name example.com;

    root /var/www/html;
    index index.html;

    location / {
        try_files \$uri \$uri/ =404;
    }
}
EOF

# Enable site
ln -sf /etc/nginx/sites-available/example.com /etc/nginx/sites-enabled/example.com

# Remove default config
rm -f /etc/nginx/sites-enabled/default

# Restart nginx
systemctl restart nginx
