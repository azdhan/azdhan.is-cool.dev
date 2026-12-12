#!/usr/bin/env bash
# Publish the site: upload the source from this folder, rebuild on the VPS.
# Run from this project folder on Windows (Git Bash).
set -euo pipefail

KEY="$HOME/.ssh/oracle-vps.key"
HOST="ubuntu@129.225.95.158"

echo "==> Uploading source to the VPS"
tar -czf /tmp/blog-site.tgz \
  --exclude=.git --exclude=public --exclude=themes \
  --exclude=.freebuff --exclude=deploy \
  hugo.toml archetypes content static layouts
scp -q -i "$KEY" /tmp/blog-site.tgz "$HOST:/tmp/blog-site.tgz"
ssh -i "$KEY" "$HOST" '
  set -e
  rm -rf /tmp/blog-site && mkdir -p /tmp/blog-site
  tar -xzf /tmp/blog-site.tgz -C /tmp/blog-site
  # Replace the source folders, so deleted posts and old layouts really go away.
  rm -rf /srv/blog/archetypes /srv/blog/content /srv/blog/layouts /srv/blog/static
  cp -a /tmp/blog-site/. /srv/blog/
  /usr/local/bin/blog
'
echo "==> Live at https://azdhan.is-cool.dev/"
