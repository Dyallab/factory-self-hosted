#!/usr/bin/env bash
# section9d self-hosted installer.
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/Dyallab/factory-self-hosted/main/install.sh | bash
#
# Idempotent: safe to re-run. Never overwrites an existing .env or config.json.
# Override the checkout directory with SECTION9_DEPLOY_DIR=/path/to/dir.
set -euo pipefail

REPO="Dyallab/factory-self-hosted"
DIR="${SECTION9_DEPLOY_DIR:-$HOME/factory-self-hosted}"

command -v docker >/dev/null 2>&1 || {
  echo "docker is required. Install it and run this again." >&2
  exit 1
}
docker compose version >/dev/null 2>&1 || {
  echo "docker compose plugin is required. Install it and run this again." >&2
  exit 1
}

if [ ! -f "$DIR/compose.yaml" ]; then
  echo "Fetching $REPO into $DIR"
  mkdir -p "$DIR"
  curl -fsSL "https://github.com/$REPO/archive/refs/heads/main.tar.gz" \
    | tar -xz --strip-components=1 -C "$DIR"
fi

cd "$DIR"

if [ ! -f .env ]; then
  echo "Creating .env from .env.example"
  cp .env.example .env
fi

gen_secret() {
  LC_ALL=C tr -dc A-Za-z0-9 </dev/urandom | head -c 48
}

fill_secret() {
  local key="$1"
  if grep -qE "^${key}=$" .env; then
    echo "Generating $key"
    local value
    value="$(gen_secret)"
    # Escape sed-sensitive chars in the value (alnum only, but be safe).
    sed -i "s|^${key}=$|${key}=${value}|" .env
  fi
}

fill_secret GITHUB_WEBHOOK_SECRET
fill_secret DASHBOARD_TOKEN

CONFIG="$HOME/.config/section9/config.json"
if [ ! -f "$CONFIG" ]; then
  echo "Creating $CONFIG skeleton (edit projects before queueing tasks)"
  mkdir -p "$(dirname "$CONFIG")"
  cat >"$CONFIG" <<'EOF'
{
  "maxUsdPerTask": 5,
  "maxParallel": 3,
  "maxTaskAttempts": 3,
  "retryCooldownMs": 900000,
  "dyallab": { "rulesRepo": "Dyallab/dyallab-rules", "rulesRef": "<full-sha>" },
  "projects": [{ "repo": "owner/name", "label": "factory", "base": "main" }],
  "escalation": { "blockedLabel": "factory:blocked" },
  "webhook": { "port": 3101 }
}
EOF
fi

echo "Pulling images"
docker compose pull

echo "Starting stack"
docker compose up -d

cat <<EOF

section9d is running from:
  $DIR

Next steps:
  1. opencode auth login            # once, GO subscription reused in container
  2. Set GH_TOKEN in $DIR/.env (repo scope), then: docker compose up -d
  3. Edit $CONFIG (projects, rules SHA)
  4. Open http://localhost:3100 (sends DASHBOARD_TOKEN from .env)

LAN access: set DASHBOARD_BIND to a LAN address in .env and re-run compose.
Tunnel: set CLOUDFLARE_TUNNEL_TOKEN and run
  docker compose --profile tunnel up -d
EOF
