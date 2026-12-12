#!/usr/bin/env bash
# One-time server setup. Runs as root on the VPS.
# Installs nginx + Hugo, copies the site to /srv/blog, opens ports, gets TLS.
set -euo pipefail

DOMAIN="azdhan.is-cool.dev"
SITE_SRC="/tmp/blog-site"          # uploaded source
SITE_DIR="/srv/blog"               # live source folder
WEB_ROOT="/var/www/${DOMAIN}"      # nginx serves this folder
HUGO_VER="0.172.0"

echo "==> 1/7 Install packages"
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq nginx git curl ca-certificates certbot python3-certbot-nginx iptables-persistent >/dev/null

echo "==> 2/7 Install Hugo ${HUGO_VER} (extended)"
if ! /usr/local/bin/hugo version 2>/dev/null | grep -q "extended"; then
  curl -fsSL -o /tmp/hugo.tgz \
    "https://github.com/gohugoio/hugo/releases/download/v${HUGO_VER}/hugo_extended_${HUGO_VER}_linux-amd64.tar.gz"
  tar -xzf /tmp/hugo.tgz -C /tmp hugo
  install -m 0755 /tmp/hugo /usr/local/bin/hugo
fi
/usr/local/bin/hugo version

echo "==> 3/7 Copy site to ${SITE_DIR}"
mkdir -p "${SITE_DIR}"
cp -a "${SITE_SRC}/." "${SITE_DIR}/"
if [ ! -d "${SITE_DIR}/themes/hugo-bearblog/.git" ]; then
  git clone --depth 1 https://github.com/janraasch/hugo-bearblog.git \
    "${SITE_DIR}/themes/hugo-bearblog"
fi
if [ ! -d "${SITE_DIR}/.git" ]; then
  cd "${SITE_DIR}"
  git init -q
  git add -A
  git -c user.email=deploy@localhost -c user.name=deploy commit -qm "Initial site"
fi

echo "==> 4/7 Make folders readable by the web server"
mkdir -p "${WEB_ROOT}"
chown -R ubuntu:ubuntu "${SITE_DIR}" "${WEB_ROOT}"
chmod -R a+rX "${WEB_ROOT}"

echo "==> 4b/7 Install the build command as /usr/local/bin/blog"
install -m 0755 /tmp/blog /usr/local/bin/blog

# Keep the theme and build output out of the site's own git history.
printf 'themes/\npublic/\nresources/\n' > "${SITE_DIR}/.gitignore"

cd "${SITE_DIR}"
if [ -d .git ] && git ls-files --error-unmatch themes/hugo-bearblog >/dev/null 2>&1; then
  git rm -r --cached -q themes/hugo-bearblog
  git -c user.email=deploy@localhost -c user.name=deploy commit -qm "Untrack theme"
fi

cat > /etc/sudoers.d/99-blog <<'SUDOERS'
ubuntu ALL=(ALL) NOPASSWD: /bin/systemctl reload nginx, /usr/sbin/nginx -t
SUDOERS
chmod 440 /etc/sudoers.d/99-blog

echo "==> 5/7 nginx site config"
cat > /etc/nginx/sites-available/"${DOMAIN}" <<'NGINX'
server {
    listen 80;
    listen [::]:80;
    server_name azdhan.is-cool.dev;

    root /var/www/azdhan.is-cool.dev;
    index index.html;

    charset utf-8;
    error_page 404 /404.html;

    location / {
        try_files $uri $uri/ =404;
    }

    # Cache images and fonts for a while, keep HTML fresh.
    location ~* \.(?:css|js|png|jpg|jpeg|gif|svg|ico|woff2?)$ {
        expires 30d;
        add_header Cache-Control "public";
        try_files $uri =404;
    }

    gzip on;
    gzip_types text/plain text/css application/xml application/rss+xml application/javascript image/svg+xml;
}
NGINX

ln -sf /etc/nginx/sites-available/"${DOMAIN}" /etc/nginx/sites-enabled/"${DOMAIN}"
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl enable --now nginx
systemctl reload nginx

echo "==> 6/7 Open ports 80 and 443 in the server firewall"
# Oracle images ship with a REJECT rule. Put ACCEPT rules above it.
iptables -C INPUT -p tcp -m multiport --dports 80,443 -j ACCEPT 2>/dev/null || \
  iptables -I INPUT 1 -p tcp -m multiport --dports 80,443 -j ACCEPT
netfilter-persistent save >/dev/null
ip6tables -C INPUT -p tcp -m multiport --dports 80,443 -j ACCEPT 2>/dev/null || \
  ip6tables -I INPUT 1 -p tcp -m multiport --dports 80,443 -j ACCEPT || true
netfilter-persistent save >/dev/null || true

echo "==> 7/7 Build the site and get a TLS certificate"
sudo -u ubuntu HOME=/home/ubuntu /usr/local/bin/blog

if getent hosts "${DOMAIN}" >/dev/null; then
  certbot --nginx -d "${DOMAIN}" \
    --non-interactive --agree-tos --register-unsafely-without-email \
    --deploy-hook "systemctl reload nginx" || echo "!! Certificate step failed. Site still works on http://"
else
  echo "!! ${DOMAIN} does not resolve yet. Skipped certificate."
fi

echo "==> DONE"
