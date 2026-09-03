# macos-bootstrap

Minimal personal macOS bootstrap centered on Homebrew.

## What it does

- installs a small set of command-line tools and desktop applications
- installs Pixi for project-specific language and package environments
- provides a helper for Git identity and a machine-specific SSH key
- documents applications intentionally deferred or installed manually

It does not clone repositories or install optional development stacks.

## Files

- `setup/bootstrap-macos.sh`: main bootstrap entry point
- `setup/Brewfile`: minimal Homebrew manifest
- `setup/configure-git-ssh.sh`: Git identity and SSH-key helper
- `setup/manual-apps.md`: manual and deferred applications

## Usage

Check which Brewfile entries are not yet installed:

```bash
DRY_RUN=1 ./setup/bootstrap-macos.sh
```

Run the bootstrap:

```bash
./setup/bootstrap-macos.sh
```

Configure Git and create a machine-specific Ed25519 SSH key:

```bash
./setup/configure-git-ssh.sh "Full Name" "email@example.com"
```

The SSH helper will not overwrite an existing key. Afterward, authenticate the
GitHub CLI and run the printed command to add the public key to GitHub.
