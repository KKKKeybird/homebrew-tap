require_relative "../lib/fn_signed_download_strategy"

cask "fn-sync" do
  version "0.2.6"
  sha256 "f608311014c1bea72e7429e18bbd0c88e62d60a68f4a44a0c1c0563b84e63f92"

  url "https://iso.liveupdate.fnnas.com/pc/fn-sync_#{version}_aarch64.dmg",
      using: FnSignedDownloadStrategy
  name "Feiniu Sync"
  name "飞牛同步"
  desc "Synchronize files with an fnOS NAS"
  homepage "https://fnnas.com/download?key=fn-sync-client"

  livecheck do
    url :homepage
    regex(/fn-sync[._-]v?(\d+(?:\.\d+)+)_aarch64\.dmg/i)
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :monterey

  app "飞牛同步.app"

  zap trash: [
    "~/Library/Application Support/com.fn-sync-client.app",
    "~/Library/Caches/com.fn-sync-client.app",
    "~/Library/Preferences/com.fn-sync-client.app.plist",
  ]
end
