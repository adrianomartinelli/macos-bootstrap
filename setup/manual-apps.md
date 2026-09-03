# Manual setup checklist

The Brewfile intentionally contains only the minimal applications needed on a
new Mac. Add optional software later when there is a concrete need.

## Install manually

- Amphetamine: install from the Mac App Store (app ID `937984704`).

## Deferred applications

- Docker Desktop
- Microsoft Office, Teams, OneDrive, and Windows App
- Slack, Zoom, Spotify, and other communication or media apps
- MacTeX
- PostgreSQL and Microsoft SQL tools
- RStudio and language-specific IDEs
- Local-model tools other than Ollama
- Institution-specific VPN and sync clients

## Post-install configuration

- Sign in to Bitwarden before configuring other application credentials.
- Configure Git and create a machine-specific SSH key with
  `./configure-git-ssh.sh "Full Name" "email@example.com"`.
- Run `gh auth login`, then use the command printed by the helper to register
  the public key with GitHub.
- Never copy a private SSH key into this repository or another cloud-synced
  folder.
