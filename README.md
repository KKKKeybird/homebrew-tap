# Homebrew Tap

Personal Homebrew tap for packages maintained by KeyBird.

## Available casks

| Cask               | Application       |
| ------------------ | ----------------- |
| `astrcopy`         | [AstrCopy](https://github.com/KKKKeybird/AstrCopy) |
| `finetune-nightly` | FineTune community nightly |
| `fn-sync`          | 飞牛同步          |
| `ghostty-icon`     | Ghostty with a local Finder icon |
| `haima-cloud`      | 海马云电脑        |
| `macchiato`        | Macchiato         |
| `moonlight-vplus`  | Moonlight V+      |
| `neovide-icon`     | Neovide with a local Finder icon |
| `qiyou`            | 奇游加速器        |
| `scriptplayerplus` | ScriptPlayer+     |
| `tmog`             | Task Manager TMOG |

```sh
brew tap KKKKeybird/tap
brew install --cask <cask>
```

Upgrade it with:

```sh
brew update
brew upgrade --cask <cask>
```

Each package has an independent sync workflow, so one unavailable upstream does
not block other updates. Cask releases are checked every six hours, and each run
changes only its own package.

For the community Nightly build, install and update with:

```sh
brew install --cask KKKKeybird/tap/finetune-nightly
brew upgrade --cask finetune-nightly
```

The Nightly uses a separate bundle identifier so it does not replace the
upstream build. It is ad-hoc signed and not notarized, and its
updates are managed by Homebrew rather than Sparkle.

## AstrCopy

```sh
brew install --cask KKKKeybird/tap/astrcopy
brew upgrade --cask KKKKeybird/tap/astrcopy
```

Requires macOS 14 or later on Intel or Apple Silicon. The sync tracks numbered
public betas and stable versions. The current beta is ad-hoc signed and has
not been notarized. Quit AstrCopy from its menu bar icon before upgrading.

## Neovide with a local icon

This macOS cask downloads the official Neovide DMG for Apple Silicon or Intel.
The sync checks both release digests before updating the version. Remove any
existing `neovide-app` cask or `neovide` formula first to free the app and CLI paths.

To use your own icon, copy it to the Homebrew configuration directory before installing.

```sh
mkdir -p "$(brew --prefix)/etc/neovide"
cp ~/Pictures/Neovide.icns "$(brew --prefix)/etc/neovide/Neovide.icns"
brew install --cask KKKKeybird/tap/neovide-icon
```

Each install or upgrade sets the Finder icon from that local file if present.
The default icon stays in place when the file is absent. The app's signed
contents stay unchanged. To use the same icon in the running Dock, set
`icon` in `~/.config/neovide/config.toml` to the absolute path of that file.

## Ghostty with a local icon

The sync tracks the stable Homebrew Ghostty cask for its version and SHA-256.
The installer uses the official Ghostty DMG and preserves the signed contents,
manual pages and shell completions. Close Ghostty and uninstall any existing
`ghostty` or `ghostty@tip` cask before switching.

```sh
mkdir -p "$(brew --prefix)/etc/ghostty"
cp ~/Pictures/Ghostty.icns "$(brew --prefix)/etc/ghostty/Ghostty.icns"
brew install --cask KKKKeybird/tap/ghostty-icon
```

The Finder icon is applied on install and upgrade if the file exists. To use
that icon in the Dock and keep updates under Homebrew control, add the following
to your Ghostty config. Substitute your Homebrew prefix if it differs.

```ini
auto-update = off
macos-icon = custom
macos-custom-icon = /opt/homebrew/etc/ghostty/Ghostty.icns
```
