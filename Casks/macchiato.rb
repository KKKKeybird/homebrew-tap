cask "macchiato" do
  version "0.2.1"
  sha256 "3390bfe5454a9e36b920d3b8bbc7f8e2f3d81684a34afecb3e29897cdc456f86"

  url "https://github.com/KKKKeybird/Macchiato/releases/download/#{version}/Macchiato.dmg"
  name "Macchiato"
  desc "Menu bar utility to prevent sleep"
  homepage "https://github.com/KKKKeybird/Macchiato"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Macchiato.app"

  caveats <<~EOS
    Enable Keep Awake from the menu bar after launching Macchiato.
    macOS may ask you to approve Macchiato Helper in System Settings
    the first time you enable lid-closed sleep control or after upgrading.
    This build is signed with Apple Development and is not notarized.
    If an earlier Macchiato build left sleep disabled, restore it once with:
      sudo pmset -a disablesleep 0
  EOS
end
