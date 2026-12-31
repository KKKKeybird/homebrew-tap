cask "finetune-nightly" do
  version "1.9.1-nightly.20261230.b019c07cf4d2"
  sha256 "8afbc12b3bc3797745017660f53b4aa6b7e248a163654cd517476754d764f7e2"

  url "https://github.com/KKKKeybird/homebrew-tap/releases/download/finetune-nightly-#{version}-504828035/FineTune-Nightly.zip"
  name "FineTune Nightly"
  desc "Per-app volume control, audio routing and EQ (community nightly)"
  homepage "https://github.com/KKKKeybird/FineTune"

  livecheck do
    skip "Version checks are handled by the FineTune Nightly sync workflow."
  end

  depends_on macos: :sequoia

  app "FineTune Nightly.app"

  caveats <<~EOS
    This build requires macOS 15.4 or later.
    This community nightly is ad-hoc signed and is not notarized by Apple.
    Allow it in System Settings > Privacy & Security if macOS blocks first launch.
    Grant audio capture, microphone and Bluetooth access when prompted as needed.
    Updates are managed by Homebrew; run brew upgrade --cask finetune-nightly.
    In-app Sparkle updates are disabled to prevent channel crossover.
  EOS
end
