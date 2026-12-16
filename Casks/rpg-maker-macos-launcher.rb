cask "rpg-maker-macos-launcher" do
  version "3.3.4"
  sha256 "e6d55b5417d6075b8258bc11580688dc30e4852bac1a34c35fa74ab07ff63962"

  url "https://github.com/m5kro/RPG-Maker-MacOS-Launcher/releases/download/#{version}/RPG-Maker-Launcher.zip"
  name "RPG Maker macOS Launcher"
  desc "Launcher for RPG Maker games"
  homepage "https://github.com/m5kro/RPG-Maker-MacOS-Launcher"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on :macos

  app "RPG-Maker-Launcher.app"

  caveats <<~EOS
    The upstream app is ad hoc signed and is not notarized.
    macOS may require approval before the first launch.
    On Apple silicon, this version launches EasyRPG and older Intel-only
    NW.js builds through Rosetta.
  EOS
end
