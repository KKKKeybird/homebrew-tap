cask "ghostty-icon" do
  version "1.4.0"
  sha256 "3a02075dbd24318d778426af41dee5507d53ecc4578ede96912ec9ce6d18d3e8"

  url "https://release.files.ghostty.org/#{version}/Ghostty.dmg"
  name "Ghostty"
  desc "Terminal emulator with a local custom icon"
  homepage "https://ghostty.org/"

  livecheck do
    url "https://release.files.ghostty.org/appcast.xml"
    strategy :sparkle, &:short_version
  end

  conflicts_with cask: [
    "ghostty",
    "ghostty@tip",
  ]
  depends_on macos: :ventura

  app "Ghostty.app"
  manpage "#{appdir}/Ghostty.app/Contents/Resources/man/man1/ghostty.1"
  manpage "#{appdir}/Ghostty.app/Contents/Resources/man/man5/ghostty.5"
  bash_completion "#{appdir}/Ghostty.app/Contents/Resources/bash-completion/completions/ghostty.bash"
  zsh_completion "#{appdir}/Ghostty.app/Contents/Resources/zsh/site-functions/_ghostty"
  fish_completion "#{appdir}/Ghostty.app/Contents/Resources/fish/vendor_completions.d/ghostty.fish"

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
                console.log("Could not apply Ghostty.icns to Ghostty")
            }
          JAVASCRIPT
          "{{appdir}}/Ghostty.app",
          "{{HOMEBREW_PREFIX}}/etc/ghostty/Ghostty.icns"
        ]
  end

  uninstall quit: "com.mitchellh.ghostty"

  zap trash: [
    "~/.cache/ghostty",
    "~/.config/ghostty",
    "~/Library/Application Support/com.mitchellh.ghostty",
    "~/Library/Caches/com.mitchellh.ghostty",
    "~/Library/HTTPStorages/com.mitchellh.ghostty",
    "~/Library/Preferences/com.mitchellh.ghostty.plist",
    "~/Library/Saved Application State/com.mitchellh.ghostty.savedState",
    "~/Library/WebKit/com.mitchellh.ghostty",
  ]

  caveats <<~EOS
    Installs the official Ghostty build. The Finder icon is applied from
    #{HOMEBREW_PREFIX}/etc/ghostty/Ghostty.icns when available.
    To let Homebrew manage updates and use this icon in the Dock, set:
      auto-update = off
      macos-icon = custom
      macos-custom-icon = #{HOMEBREW_PREFIX}/etc/ghostty/Ghostty.icns
  EOS
end
