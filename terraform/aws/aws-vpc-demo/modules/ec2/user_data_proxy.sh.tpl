#!/bin/bash
set -euxo pipefail

# -----------------------------------------------------------------------------
# 1. System update + install nginx
# -----------------------------------------------------------------------------
apt-get update -y
apt-get upgrade -y
apt-get install -y nginx curl telnet

# -----------------------------------------------------------------------------
# 2. Enable and start nginx
# -----------------------------------------------------------------------------
systemctl enable nginx
systemctl start nginx

# -----------------------------------------------------------------------------
# 3. Remove default configs
# -----------------------------------------------------------------------------
rm -f /etc/nginx/sites-enabled/default

# -----------------------------------------------------------------------------
# 4. Create reverse proxy config
#    Proxy ALL traffic to private instance on port 80
#	 Fallback to local page if backend unavailable
# -----------------------------------------------------------------------------
cat > /etc/nginx/sites-available/reverse-proxy.conf <<'EOF'
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name proxy.example.com;

    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;

    proxy_intercept_errors on;
    error_page 502 503 504 = @fallback;

    location / {
        proxy_pass http://${backend_private_ip}:80/;
        proxy_redirect off;
        proxy_connect_timeout 10s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }

    location @fallback {
        root /var/www/proxy;
        try_files /index.html =503;
    }

    access_log /var/log/nginx/proxy-access.log;
    error_log  /var/log/nginx/proxy-error.log;
}
EOF

# -----------------------------------------------------------------------------
# 5. Enable config
# -----------------------------------------------------------------------------
ln -sf /etc/nginx/sites-available/reverse-proxy.conf /etc/nginx/sites-enabled/reverse-proxy.conf

# -----------------------------------------------------------------------------
# 6. "I'm the proxy" page in case backend is unavailable
# -----------------------------------------------------------------------------
mkdir -p /var/www/proxy
cat > /var/www/proxy/index.html <<'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Proxy is alive</title>
</head>
<body style="font-family: sans-serif; text-align: center; padding: 100px;">
    <h1>Reverse Proxy is running</h1>
    <p>Request is being forwarded to the private backend instance...</p>
    <p>If you see this page backend is misconfigured or down.</p>
</body>
</html>
EOF

# -----------------------------------------------------------------------------
# 7. Test config syntax and restart nginx
# -----------------------------------------------------------------------------
nginx -t
systemctl restart nginx

echo "Reverse proxy configuration completed"
