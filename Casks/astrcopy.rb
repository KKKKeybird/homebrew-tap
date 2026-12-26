cask "astrcopy" do
  version "0.5.0-beta.1"
  sha256 "178185537e03babce392579508139a38b179f9b20e201df7307992d6316841e4"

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
