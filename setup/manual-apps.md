# Manual app inventory

This file was derived from the current contents of `/Applications` and `~/Applications`.

## Included in the core Homebrew profile

These apps are included directly in `setup/Brewfile.core` because they are both Homebrew-installable and part of the default new-machine baseline:

- `Bitwarden.app` -> `bitwarden`
- `ChatGPT.app` -> `chatgpt`
- `Claude.app` -> `claude`
- `Codex.app` -> `codex-app`
- `Google Chrome.app` -> `google-chrome`
- `iTerm.app` -> `iterm2`
- `JetBrains Toolbox.app` -> `jetbrains-toolbox`
- `Microsoft Teams.app` -> `microsoft-teams`
- `PyCharm Professional Edition.app` -> `pycharm`
- `Rectangle.app` -> `rectangle`
- `Slack.app` -> `slack`
- `Spotify.app` -> `spotify`
- `WhatsApp.app` -> `whatsapp`
- `zoom.us.app` -> `zoom`
- `Zotero.app` -> `zotero`

## Available through Homebrew, but kept in add-ons

These apps have a confident Homebrew match but are intentionally excluded from the default setup to keep a new machine lean:

- `AlDente.app` -> `aldente`
- `AltTab.app` -> `alt-tab`
- `Anki.app` -> `anki`
- `Discord.app` -> `discord`
- `Docker.app` -> `docker-desktop`
- `JetBrains Gateway.app` -> `jetbrains-gateway`
- `LastPass.app` -> `lastpass`
- `LM Studio.app` -> `lm-studio`
- `Microsoft Excel.app` -> `microsoft-excel`
- `Microsoft PowerPoint.app` -> `microsoft-powerpoint`
- `Microsoft Word.app` -> `microsoft-word`
- `Notion.app` -> `notion`
- `Ollama.app` -> `ollama-app`
- `OneDrive.app` -> `onedrive`
- `Postman.app` -> `postman`
- `RStudio.app` -> `rstudio`
- `Steam.app` -> `steam`
- `Twingate.app` -> `twingate`
- `VLC.app` -> `vlc`
- `Windows App.app` -> `windows-app`

## Not restored through Homebrew

These apps were left out of the brew bootstrap because the match was ambiguous, they are more commonly App Store installs, or they usually come from direct/enterprise distribution:

- `AdBlock.app`: likely direct download or App Store utility
- `Amphetamine.app`: likely App Store app
- `AnyConnect.app`: enterprise or VPN-specific installer
- `Apple Configurator.app`: Apple/App Store distribution
- `Enchanted.app`: likely App Store or direct download
- `EyeBreak.app`: no confident Homebrew cask match found
- `Folder Peek.app`: no confident Homebrew cask match found
- `FortiClient.app`: enterprise or VPN-specific installer
- `FortiClientUninstaller.app`: companion uninstaller, not something to restore
- `iTermAI.app`: bundled helper or plugin-style app, not restored independently
- `iTermBrowserPlugin.app`: bundled helper or plugin-style app, not restored independently
- `Ivanti Secure Access.app`: enterprise or VPN-specific installer
- `Notion Web Clipper.app`: browser-extension style companion, not restored independently
- `Owlfiles.app`: likely App Store or direct download
- `polybox.app`: institution-specific sync/download utility
- `R.app`: typically installed from CRAN or another direct distribution
- `Rabattcorner.app`: region-specific direct installer
- `WorkingHours.app`: likely App Store app

## Apps to review manually

These may be worth deciding on separately because they are personal, commercial, or not obviously part of the core workstation bootstrap:

- `Claude Code URL Handler.app`
- `microsoft-remote-desktop` is available in `setup/Brewfile.addons`, even though the visible app on this Mac is now `Windows App.app`
