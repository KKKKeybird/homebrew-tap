# Homebrew Tap

Personal Homebrew tap for packages maintained by KeyBird.

## Available casks

| Cask               | Application       |
| ------------------ | ----------------- |
| `finetune-nightly` | FineTune community nightly |
| `fn-sync`          | 飞牛同步          |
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
