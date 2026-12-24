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

  preflight_steps do
    run "/bin/sh",
        args: [
          "-ec", <<~'SH',
            app=$1
            icons=$2
            [ -f "$icons/Ghostty.icns" ] || exit 0
            # Store the original ICNS as Finder's custom icon resource outside Contents.
            badge="$app/Icon$(printf '\r')"
            work=$(/usr/bin/mktemp -d -t ghostty-icon)
            source_file="$work/icon.r"
            trap '/bin/rm -f "$source_file" "$work/badge"; /bin/rmdir "$work"' EXIT
            printf '%s\n' "read 'icns' (-16455) \"Ghostty.icns\";" > "$source_file"
            /usr/bin/Rez -i "$icons" "$source_file" -o "$work/badge"
            /usr/bin/SetFile -a V "$work/badge"
            /bin/cp "$work/badge" "$badge"
            /usr/bin/SetFile -a C "$app"
            /usr/bin/touch "$app"
          SH
          "ghostty-icon",
          "{{staged_path}}/Ghostty.app",
          "{{HOMEBREW_PREFIX}}/etc/ghostty"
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
