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
    首次打开若提示无法验证开发者，请先核对来源。确认可信后，可在
    系统设置 > 隐私与安全性 中为 AstrCopy 选择“仍要打开”。
    若提示软件已损坏或含恶意软件，请停止安装。详见 https://support.apple.com/zh-cn/102445
  EOS
end
