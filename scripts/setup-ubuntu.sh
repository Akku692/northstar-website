#!/usr/bin/env bash
# Run on the Ubuntu 22.04/24.04 VM (ubuntu-web) as a non-root sudo user, from the repo root.
# Prerequisite: Tailscale installed and connected (sudo tailscale up).
# Usage: sudo bash scripts/setup-ubuntu.sh
set -euo pipefail

DNS_NAME="company-website.internal"
TS_RANGE="100.64.0.0/10"

# 1. Install Nginx and openssl
apt-get update
apt-get install -y nginx openssl

# 2. Tailscale IP
TS_IP="$(tailscale ip -4 | head -n1)"
[ -n "$TS_IP" ] || { echo "Tailscale has no IPv4 address. Run: sudo tailscale up"; exit 1; }
echo "Tailscale IP: ${TS_IP}"

# 3. Hide version information
cat > /etc/nginx/conf.d/security.conf <<'EOF'
server_tokens off;
EOF

# 4. Self-signed certificate (optional but encouraged)
mkdir -p /etc/ssl/company-website
openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
  -keyout /etc/ssl/company-website/selfsigned.key \
  -out    /etc/ssl/company-website/selfsigned.crt \
  -subj "/CN=${DNS_NAME}" \
  -addext "subjectAltName=DNS:${DNS_NAME}"
chmod 600 /etc/ssl/company-website/selfsigned.key

# 5. Replace the default page with the team website
rm -f /etc/nginx/sites-enabled/default /var/www/html/index.nginx-debian.html
mkdir -p /var/www/company-website
cp -r internal/* /var/www/company-website/
chown -R www-data:www-data /var/www/company-website

# 6. Nginx site bound to the Tailscale IP
sed "s/100\.x\.y\.z/${TS_IP}/g" deploy/nginx-internal.conf > /etc/nginx/sites-available/company-website
ln -sf /etc/nginx/sites-available/company-website /etc/nginx/sites-enabled/company-website
nginx -t
systemctl enable --now nginx
systemctl reload nginx

# 7. UFW: deny all inbound, allow only from the Tailscale range
ufw --force reset
ufw default deny incoming
ufw default allow outgoing
ufw allow from "${TS_RANGE}" to any port 80  proto tcp comment 'HTTP from Tailscale'
ufw allow from "${TS_RANGE}" to any port 443 proto tcp comment 'HTTPS from Tailscale'
ufw allow from "${TS_RANGE}" to any port 22  proto tcp comment 'SSH admin from Tailscale'
ufw --force enable
ufw status verbose

echo
echo "Done. From a Tailscale-connected domain-joined client:"
echo "  nslookup ${DNS_NAME}"
echo "  https://${DNS_NAME}   (accept the self-signed certificate warning)"
echo "Check version hiding:  curl -skI https://${DNS_NAME} | grep -i server"
