cask "astrcopy" do
  version "0.4.0-beta.1"
  sha256 "13503fa61f353ef799204abdecff5f1a43b273a70af0eb9cd014f8a8ddde49a1"

  url "https://github.com/KKKKeybird/AstrCopy/releases/download/v#{version}/AstrCopy-#{version}-universal-adhoc.zip"
  name "AstrCopy"
  desc "Finder file transfers with resumable copies and SHA-256 verification"
  homepage "https://github.com/KKKKeybird/AstrCopy"

  livecheck do
    skip "The AstrCopy sync workflow checks stable releases and public betas."
  end

  depends_on macos: :sonoma

  app "AstrCopy.app"

  caveats <<~EOS
    Launch AstrCopy once, then select files in Finder and choose Services > AstrCopy.
    Closing the window leaves AstrCopy running in the menu bar. Quit it before upgrading.
    This build uses an ad-hoc signature without Apple notarization.
  EOS
end
