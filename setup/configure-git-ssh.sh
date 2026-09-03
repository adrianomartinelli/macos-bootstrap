#!/usr/bin/env bash

set -euo pipefail

if (( $# != 2 )); then
  echo "Usage: $0 \"Full Name\" \"email@example.com\"" >&2
  exit 1
fi

git_user_name="$1"
git_user_email="$2"
ssh_key_path="${SSH_KEY_PATH:-$HOME/.ssh/id_ed25519}"

git config --global user.name "$git_user_name"
git config --global user.email "$git_user_email"
git config --global init.defaultBranch main

mkdir -p "$(dirname "$ssh_key_path")"
chmod 700 "$(dirname "$ssh_key_path")"

if [[ -e "$ssh_key_path" || -e "$ssh_key_path.pub" ]]; then
  echo "SSH key already exists at $ssh_key_path; leaving it unchanged."
else
  echo "Creating a machine-specific Ed25519 key. Choose a passphrase when prompted."
  ssh-keygen -t ed25519 -C "$git_user_email" -f "$ssh_key_path"
fi

echo
echo "Git identity configured as:"
git config --global --get-regexp '^user\.(name|email)$'
echo
echo "Public SSH key:"
cat "$ssh_key_path.pub"
echo
echo "After 'gh auth login', register it with:"
echo "  gh ssh-key add '$ssh_key_path.pub' --title \"$(scutil --get ComputerName 2>/dev/null || hostname)\""
