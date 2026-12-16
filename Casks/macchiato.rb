cask "macchiato" do
  version "0.2.3"
  sha256 "5e4cf1981bd0876a95a7986400f5c38b51827522462a881c0e7505bd49dc59ee"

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
    If an earlier build left sleep disabled, turn Keep Awake on and then off
    to restore normal sleep.
  EOS
end
