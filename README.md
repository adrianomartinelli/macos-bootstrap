# macos-bootstrap

Personal macOS bootstrap centered on Homebrew.

## What it does

- installs brew-managed CLI tools and desktop applications from `setup/Brewfile`
- recreates `~/projects`
- clones GitHub repositories that have had remote activity in the last 6 months
- documents applications that still need manual installation in `setup/manual-apps.md`

## Files

- `setup/bootstrap-macos.sh`: main bootstrap entrypoint
- `setup/Brewfile`: Homebrew formulas and casks
- `setup/manual-apps.md`: apps not reliably restored through Homebrew

## Usage

Preview project selection without installing or cloning:

```bash
DRY_RUN=1 SKIP_BREW_BUNDLE=1 ./setup/bootstrap-macos.sh
```

Run the full bootstrap:

```bash
./setup/bootstrap-macos.sh
```

For private repositories, authenticate GitHub first:

```bash
gh auth login
```

or export `GH_TOKEN`.
