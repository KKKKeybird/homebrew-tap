cask "astrcopy" do
  version "1.0.0"
  sha256 "de23c03c57ed9f0eaefe5964095e738e49d452c7b2910a06166cd84641f9e1c8"

  url "https://github.com/KKKKeybird/AstrCopy/releases/download/v#{version}/AstrCopy-#{version}-universal-adhoc.zip"
  name "AstrCopy"
  desc "Finder file transfers with resumable copies and SHA-256 verification"
  homepage "https://github.com/KKKKeybird/AstrCopy"

  livecheck do
    skip "The AstrCopy sync workflow checks stable releases."
  end

  depends_on macos: :sonoma

  app "AstrCopy.app"

  caveats <<~EOS
    Launch AstrCopy once, then select files in Finder and choose Services > AstrCopy.
    Closing the window leaves AstrCopy running in the menu bar. Quit it before upgrading.
    This build uses an ad-hoc signature without Apple notarization.
  EOS
end
