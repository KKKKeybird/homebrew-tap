cask "neovide-icon" do
  arch arm: "aarch64", intel: "x86_64"

  version "0.17.7"
  sha256 arm:   "58c48de2d87d2ee396ee119d11b14e29259d9395cd609128613ce3fc2191be84",
         intel: "10a2b79461e3f28fa8deffbfa11c9eb5a001c7843921f516156eb6364945f0a4"

  url "https://github.com/neovide/neovide/releases/download/#{version}/Neovide-#{arch}-apple-darwin.dmg"
  name "Neovide"
  desc "Neovim client with a local custom icon"
  homepage "https://neovide.dev/"

  livecheck do
    url :url
    strategy :github_latest
  end

  conflicts_with cask: "neovide-app"
  depends_on formula: "neovim"
  depends_on macos: :monterey

  app "Neovide.app"
  binary "#{appdir}/Neovide.app/Contents/MacOS/neovide"

  postflight_steps do
    run "/usr/bin/osascript",
        args: [
          "-l", "JavaScript", "-e", <<~JAVASCRIPT,
            ObjC.import("AppKit")
            function run(argv) {
              const file = argv[1]
              if (!$.NSFileManager.defaultManager.fileExistsAtPath(file)) return
              const image = $.NSImage.alloc.initWithContentsOfFile(file)
              if (!image.isValid || !$.NSWorkspace.sharedWorkspace.setIconForFileOptions(image, argv[0], 0))
                console.log("Could not apply Neovide.icns to Neovide")
            }
          JAVASCRIPT
          "{{appdir}}/Neovide.app",
          "{{HOMEBREW_PREFIX}}/etc/neovide/Neovide.icns"
        ]
  end

  zap trash: [
    "~/Library/Application Support/neovide",
    "~/Library/Saved Application State/com.neovide.neovide.savedState",
  ]

  caveats <<~EOS
    Installs the official Neovide build. If present,
    #{HOMEBREW_PREFIX}/etc/neovide/Neovide.icns is applied as the Finder icon.
    Set icon in ~/.config/neovide/config.toml for the running Dock icon.
  EOS
end
