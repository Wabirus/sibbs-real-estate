#!/usr/bin/env bash
set -euo pipefail

APP_DIR="$PWD"
REL_PATH="${APP_DIR#"$HOME"/}"

echo "==> App directory: $APP_DIR"

# Auto-detect the CloudLinux Node.js virtual environment for this app root
VENV_ACTIVATE=$(ls -1d "$HOME/nodevenv/$REL_PATH"/*/bin/activate 2>/dev/null | sort -V | tail -n 1 || true)

if [ -z "$VENV_ACTIVATE" ] || [ ! -f "$VENV_ACTIVATE" ]; then
  echo "ERROR: Could not find Node.js virtual environment at $HOME/nodevenv/$REL_PATH/*/bin/activate"
  echo "Check your Application Root in cPanel -> Setup Node.js App."
  exit 1
fi

echo "==> Activating virtual environment: $VENV_ACTIVATE"
# shellcheck disable=SC1090
source "$VENV_ACTIVATE"

echo "==> Node $(node -v) | npm $(npm -v)"

echo "==> Installing dependencies"
# Use npm install (not npm ci) to preserve cPanel's node_modules symlink
npm install --no-audit --no-fund

echo "==> Building Next.js app"
npm run build

echo "==> Restarting cPanel Node.js app (Passenger)"
mkdir -p tmp
touch tmp/restart.txt

echo "==> Deployment complete!"

