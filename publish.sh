#!/usr/bin/env bash
# Commit, push to GitHub, then rebuild the live site on the VPS.
# Run from this folder in Git Bash: bash publish.sh "add: ctrl review"
set -euo pipefail

git add -A
if git diff --cached --quiet; then
  echo "Nothing new to publish."
  exit 0
fi

git commit -m "${1:-update site}"
git push
bash deploy.sh
