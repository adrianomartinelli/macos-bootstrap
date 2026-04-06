#!/usr/bin/env bash

set -euo pipefail

if [[ "${TRACE:-0}" == "1" ]]; then
  set -x
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CORE_BREWFILE_PATH="${CORE_BREWFILE_PATH:-$SCRIPT_DIR/Brewfile.core}"
ADDONS_BREWFILE_PATH="${ADDONS_BREWFILE_PATH:-$SCRIPT_DIR/Brewfile.addons}"
PROJECTS_DIR="${PROJECTS_DIR:-$HOME/projects}"
LOOKBACK_MONTHS="${LOOKBACK_MONTHS:-6}"
CUTOFF_DATE="${CUTOFF_DATE:-}"
DRY_RUN="${DRY_RUN:-0}"
SKIP_BREW_BUNDLE="${SKIP_BREW_BUNDLE:-0}"
INSTALL_ADDONS="${INSTALL_ADDONS:-0}"

readonly REPO_SPECS=(
  "DELi|https://github.com/Popov-Lab-UNC/DELi.git"
  "PCa|git@github.com:AI4SCR/PCa.git"
  "adrianomartinelli|git@github.com:adrianomartinelli/adrianomartinelli.git"
  "advanced-llm-workshop|git@github.com:sdsc-innovation/advanced-llm-workshop.git"
  "ai4bmr-core|git@github.com:AI4SCR/ai4bmr-core.git"
  "ai4bmr-datasets|git@github.com:AI4SCR/ai4bmr-datasets.git"
  "ai4bmr-imc|git@github.com:AI4SCR/ai4bmr-imc.git"
  "ai4bmr-learn|git@github.com:AI4SCR/ai4bmr-learn.git"
  "bdsc-wiki|git@github.com:AI4SCR/bdsc-wiki.git"
  "cv|git@github.com:adrianomartinelli/cv.git"
  "delt-hit|git@github.com:DELTechnology/delt-hit.git"
  "dino|git@github.com:AI4SCR/dino.git"
  "esm|git@github.com:facebookresearch/esm.git"
  "fm-xenium|git@github.com:AI4SCR/fm-xenium.git"
  "kaiko-omics|git@github.com:kaiko-ai/kaiko-omics.git"
  "mae|git@github.com:AI4SCR/mea.git"
  "mesothelioma|git@github.com:bdsc-tds/mesothelioma.git"
  "omics-embeddings|git@github.com:AI4SCR/omics-embeddings.git"
  "phd-thesis|git@github.com:adrianomartinelli/phd-thesis.git"
  "virtues|git@github.com:bunnelab/virtues.git"
  "xenium-hne-fusion|git@github.com:AI4SCR/xenium-hne-fusion.git"
)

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

ensure_dependencies() {
  local missing=()

  for cmd in git curl /usr/bin/python3; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
      missing+=("$cmd")
    fi
  done

  if (( ${#missing[@]} > 0 )); then
    echo "Missing required commands: ${missing[*]}" >&2
    exit 1
  fi
}

ensure_brewfiles() {
  if [[ ! -f "$CORE_BREWFILE_PATH" ]]; then
    echo "Missing core Brewfile at $CORE_BREWFILE_PATH" >&2
    exit 1
  fi

  if [[ "$INSTALL_ADDONS" == "1" && ! -f "$ADDONS_BREWFILE_PATH" ]]; then
    echo "Missing add-ons Brewfile at $ADDONS_BREWFILE_PATH" >&2
    exit 1
  fi
}

calculate_cutoff_date() {
  if [[ -n "$CUTOFF_DATE" ]]; then
    return
  fi

  if date -v-"${LOOKBACK_MONTHS}"m +%F >/dev/null 2>&1; then
    CUTOFF_DATE="$(date -v-"${LOOKBACK_MONTHS}"m +%F)"
  else
    CUTOFF_DATE="$(date -d "${LOOKBACK_MONTHS} months ago" +%F)"
  fi
}

run_brew_bundle() {
  local brewfile_path="$1"
  local label="$2"

  if [[ "$SKIP_BREW_BUNDLE" == "1" ]]; then
    echo "Skipping Homebrew bundle for $label because SKIP_BREW_BUNDLE=1."
    return
  fi

  echo "Applying $label Homebrew bundle from $brewfile_path..."
  if [[ "$DRY_RUN" == "1" ]]; then
    brew bundle check --file="$brewfile_path" || true
    return
  fi

  brew bundle --file="$brewfile_path"
}

run_selected_brew_bundles() {
  run_brew_bundle "$CORE_BREWFILE_PATH" "core"

  if [[ "$INSTALL_ADDONS" == "1" ]]; then
    run_brew_bundle "$ADDONS_BREWFILE_PATH" "add-ons"
  else
    echo "Skipping add-ons bundle. Set INSTALL_ADDONS=1 to include optional tools."
  fi
}

ensure_projects_dir() {
  mkdir -p "$PROJECTS_DIR"
}

repo_slug_from_url() {
  local remote_url="$1"
  local slug

  slug="${remote_url#git@github.com:}"
  slug="${slug#https://github.com/}"
  slug="${slug#http://github.com/}"
  slug="${slug#ssh://git@github.com/}"
  slug="${slug%.git}"
  printf '%s\n' "$slug"
}

github_auth_header() {
  if [[ -n "${GH_TOKEN:-}" ]]; then
    printf 'Authorization: Bearer %s\n' "$GH_TOKEN"
  elif [[ -n "${GITHUB_TOKEN:-}" ]]; then
    printf 'Authorization: Bearer %s\n' "$GITHUB_TOKEN"
  else
    return 1
  fi
}

fetch_repo_metadata() {
  local repo_slug="$1"
  local response=""

  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    gh api "repos/$repo_slug" 2>/dev/null && return 0
  fi

  if header="$(github_auth_header 2>/dev/null)"; then
    curl -fsSL -H "$header" -H "Accept: application/vnd.github+json" \
      "https://api.github.com/repos/$repo_slug" && return 0
  fi

  curl -fsSL -H "Accept: application/vnd.github+json" \
    "https://api.github.com/repos/$repo_slug"
}

extract_clone_url_from_json() {
  /usr/bin/python3 -c 'import json, sys; data=json.load(sys.stdin); print(data.get("ssh_url") or data.get("clone_url", ""))'
}

extract_pushed_at_from_json() {
  /usr/bin/python3 -c 'import json, sys; data=json.load(sys.stdin); print(data.get("pushed_at", ""))'
}

is_repo_active() {
  local pushed_at="$1"
  local pushed_date="${pushed_at%%T*}"

  [[ -n "$pushed_date" && "$pushed_date" > "$CUTOFF_DATE" || "$pushed_date" == "$CUTOFF_DATE" ]]
}

clone_active_projects() {
  local spec name remote_url repo_slug metadata pushed_at clone_url destination
  local -a active_repos=()
  local -a skipped_inactive=()
  local -a skipped_existing=()
  local -a skipped_unreachable=()

  echo "Checking candidate GitHub repositories for activity since $CUTOFF_DATE..."

  for spec in "${REPO_SPECS[@]}"; do
    IFS='|' read -r name remote_url <<<"$spec"
    repo_slug="$(repo_slug_from_url "$remote_url")"
    destination="$PROJECTS_DIR/$name"

    if [[ -d "$destination/.git" ]]; then
      skipped_existing+=("$name (already cloned)")
      continue
    fi

    if ! metadata="$(fetch_repo_metadata "$repo_slug" 2>/dev/null)"; then
      skipped_unreachable+=("$name ($repo_slug)")
      continue
    fi

    pushed_at="$(printf '%s' "$metadata" | extract_pushed_at_from_json)"
    clone_url="$(printf '%s' "$metadata" | extract_clone_url_from_json)"
    if [[ -z "$clone_url" ]]; then
      clone_url="$remote_url"
    fi

    if is_repo_active "$pushed_at"; then
      if [[ "$DRY_RUN" == "1" ]]; then
        echo "Would clone $name from $clone_url (last push: $pushed_at)..."
      else
        echo "Cloning $name from $clone_url (last push: $pushed_at)..."
        git clone "$clone_url" "$destination"
      fi
      active_repos+=("$name ($pushed_at)")
    else
      skipped_inactive+=("$name ($pushed_at)")
    fi
  done

  echo
  echo "Project restore summary"
  echo "  Active repos cloned: ${#active_repos[@]}"
  echo "  Already present: ${#skipped_existing[@]}"
  echo "  Inactive repos skipped: ${#skipped_inactive[@]}"
  echo "  Unreachable/private repos skipped: ${#skipped_unreachable[@]}"

  if (( ${#skipped_unreachable[@]} > 0 )); then
    echo
    echo "Skipped because GitHub metadata was unavailable:"
    printf '  - %s\n' "${skipped_unreachable[@]}"
    echo "  Tip: export GH_TOKEN or run 'gh auth login' before rerunning for private repos."
  fi
}

main() {
  ensure_macos
  brew_shellenv
  ensure_homebrew
  brew_shellenv
  ensure_dependencies
  ensure_brewfiles
  calculate_cutoff_date

  run_selected_brew_bundles
  ensure_projects_dir
  clone_active_projects

  echo
  echo "Done."
  echo "Manual-install app inventory: $SCRIPT_DIR/manual-apps.md"
  echo "Core Brewfile: $CORE_BREWFILE_PATH"
  if [[ "$INSTALL_ADDONS" == "1" ]]; then
    echo "Add-ons Brewfile: $ADDONS_BREWFILE_PATH"
  fi
  if [[ "$DRY_RUN" == "1" ]]; then
    echo "Dry run mode was enabled, so no clones were created."
  fi
}

main "$@"
