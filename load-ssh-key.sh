#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 /path/to/private_key" >&2
  exit 1
fi

KEY_PATH="$1"

if [[ ! -f "$KEY_PATH" ]]; then
  echo "Error: Key file not found at '$KEY_PATH'" >&2
  exit 1
fi

# Use XDG_RUNTIME_DIR (/run/user/<uid>) when available; it lives until reboot
RUNTIME_DIR="${XDG_RUNTIME_DIR:-/tmp}"
SOCK_PATH="${RUNTIME_DIR}/ssh-agent-${UID}.sock"
export SSH_AUTH_SOCK="$SOCK_PATH"

# Check if an agent is already responding on this socket (exit code 2 means no identities yet, which is fine)
if ! ssh-add -l >/dev/null 2>&1 && [[ $? -eq 2 ]]; then
  :
elif ! ssh-add -l >/dev/null 2>&1; then
  # Remove stale socket file if the previous agent process died
  rm -f "$SOCK_PATH"
  eval "$(ssh-agent -s -a "$SOCK_PATH")" >/dev/null
fi

# Add the key (prompts for passphrase if the key is encrypted)
ssh-add "$KEY_PATH"
ssh-add -l

echo "Key loaded into persistent agent ($SSH_AUTH_SOCK) until reboot."
