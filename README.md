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

[Test tap](https://github.com/KKKKeybird/homebrew-tap/actions/workflows/test.yml)
checks changed packages on pull requests. Direct pushes to `main` skip it.
Documentation-only changes need no macOS runner. For a full check of every
cask and formula, open **Actions → Test tap → Run workflow**.

For the community Nightly build, install and update with:

```sh
brew install --cask KKKKeybird/tap/finetune-nightly
brew upgrade --cask finetune-nightly
```

The Nightly uses a separate bundle identifier so it does not replace the
upstream build. It is ad-hoc signed and not notarized, and its
updates are managed by Homebrew rather than Sparkle.

## AstrCopy

Choose one channel. Both follow stable releases, share the same Finder service
and use the same task history. Quit AstrCopy from its menu bar before upgrades.

**Prebuilt universal app** for Apple Silicon and Intel, macOS 14 or later.

```sh
brew install --cask KKKKeybird/tap/astrcopy
brew upgrade --cask KKKKeybird/tap/astrcopy
```

The app is ad-hoc signed and has no Apple notarization. If macOS cannot verify
the developer, confirm the source and integrity first. Follow
[Apple’s guidance](https://support.apple.com/102445) only if you trust the app.
Stop if macOS reports damage or malware. The cask preserves Gatekeeper checks.

**Build locally** with Xcode 26 or later. Homebrew checks the release tarball's
SHA-256 and builds for the current architecture. No paid developer account is
needed. Launch with `astrcopy-source`, or show the app in Finder with
`astrcopy-source --reveal`. Leave the bundle in its Homebrew-managed location.

```sh
brew install --formula KKKKeybird/tap/astrcopy-source
astrcopy-source
```

To upgrade the source build, run `brew upgrade --formula KKKKeybird/tap/astrcopy-source`.
See the [installation and switching guide](https://github.com/KKKKeybird/AstrCopy/blob/main/docs/install.md).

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
