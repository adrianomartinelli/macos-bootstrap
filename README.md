# macos-bootstrap

Personal macOS bootstrap centered on Homebrew.

## What it does

- installs brew-managed CLI tools and desktop applications from split Homebrew manifests
- recreates `~/projects`
- clones GitHub repositories that have had remote activity in the last 6 months
- documents applications that still need manual installation in `setup/manual-apps.md`

## Files

- `setup/bootstrap-macos.sh`: main bootstrap entrypoint
- `setup/Brewfile.core`: lean baseline for a new machine
- `setup/Brewfile.addons`: optional tools and apps
- `setup/manual-apps.md`: apps not reliably restored through Homebrew

## Install profiles

- `core` is the default and contains the tools you are very likely to need on a fresh machine.
- `add-ons` contains optional tools, heavier dev apps, fonts, and niche utilities.

## Usage

Preview project selection without installing or cloning:

```bash
DRY_RUN=1 SKIP_BREW_BUNDLE=1 ./setup/bootstrap-macos.sh
```

Run the default core bootstrap:

```bash
./setup/bootstrap-macos.sh
```

Run core plus add-ons:

```bash
INSTALL_ADDONS=1 ./setup/bootstrap-macos.sh
```

For private repositories, authenticate GitHub first:

```bash
gh auth login
```

or export `GH_TOKEN`.
