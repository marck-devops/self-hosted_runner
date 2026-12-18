#!/usr/bin/env bash
# Installs and registers a GitHub Actions runner as a systemd service.
# Usage: install-runner.sh <repo_url> <runner_name> <labels_csv> <runner_version>
# The PAT is read from the GH_PAT environment variable so it never lands on disk or in argv.
set -euo pipefail

REPO_URL="$1"
RUNNER_NAME="$2"
LABELS="$3"
RUNNER_VERSION="$4"

: "${GH_PAT:?GH_PAT environment variable is required}"

OWNER_REPO="${REPO_URL#https://github.com/}"
RUNNER_DIR="/home/$(whoami)/actions-runner"

# Wait for cloud-init to finish so apt isn't locked
cloud-init status --wait >/dev/null 2>&1 || true

sudo apt-get update -y
sudo apt-get install -y curl jq tar

mkdir -p "$RUNNER_DIR"
cd "$RUNNER_DIR"

curl -fsSL -o runner.tar.gz \
  "https://github.com/actions/runner/releases/download/v${RUNNER_VERSION}/actions-runner-linux-x64-${RUNNER_VERSION}.tar.gz"
tar xzf runner.tar.gz
rm -f runner.tar.gz

sudo ./bin/installdependencies.sh

# Exchange the PAT for a short-lived registration token
REG_TOKEN=$(curl -fsSL -X POST \
  -H "Authorization: Bearer ${GH_PAT}" \
  -H "Accept: application/vnd.github+json" \
  "https://api.github.com/repos/${OWNER_REPO}/actions/runners/registration-token" | jq -r .token)

if [ -z "$REG_TOKEN" ] || [ "$REG_TOKEN" = "null" ]; then
  echo "Failed to obtain registration token" >&2
  exit 1
fi

./config.sh --unattended \
  --url "$REPO_URL" \
  --token "$REG_TOKEN" \
  --name "$RUNNER_NAME" \
  --labels "$LABELS" \
  --replace

# Install as a systemd service so it survives reboots
sudo ./svc.sh install "$(whoami)"
sudo ./svc.sh start
sudo ./svc.sh status

