cask "macchiato" do
  version "0.2.2"
  sha256 "d05d91b381bbbf2512cf11128d7f224112751e5946c2cb69756ed052fd03c86b"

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
