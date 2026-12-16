cask "macchiato" do
  version "0.2.0"
  sha256 "98769970549b17008aa6daffbe1d6b6c80f87b87d339d0639968b6d3d179c092"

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
