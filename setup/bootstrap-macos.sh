#!/usr/bin/env bash

set -euo pipefail

if [[ "${TRACE:-0}" == "1" ]]; then
  set -x
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BREWFILE_PATH="${BREWFILE_PATH:-$SCRIPT_DIR/Brewfile}"
DRY_RUN="${DRY_RUN:-0}"

brew_shellenv() {
  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
}

ensure_macos() {
  if [[ "$(uname -s)" != "Darwin" ]]; then
    echo "This bootstrap is intended for macOS only." >&2
    exit 1
  fi
}

ensure_homebrew() {
  if command -v brew >/dev/null 2>&1; then
    return
  fi

  echo "Installing Homebrew..."
  NONINTERACTIVE=1 /bin/bash -c \
    "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  brew_shellenv
}

apply_brewfile() {
  if [[ ! -f "$BREWFILE_PATH" ]]; then
    echo "Missing Brewfile at $BREWFILE_PATH" >&2
    exit 1
  fi

  if [[ "$DRY_RUN" == "1" ]]; then
    echo "Checking packages in $BREWFILE_PATH..."
    brew bundle check --file="$BREWFILE_PATH" --verbose || true
    return
  fi

  echo "Installing packages from $BREWFILE_PATH..."
  brew bundle --file="$BREWFILE_PATH"
}

main() {
  ensure_macos
  brew_shellenv
  ensure_homebrew
  brew_shellenv
  apply_brewfile

  echo
  echo "Base setup complete. No repositories were cloned."
  echo "Next: configure Git identity and create a machine-specific SSH key."
}

main "$@"
