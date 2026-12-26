class AstrcopySource < Formula
  desc "Build the AstrCopy Finder file transfer app locally from source"
  homepage "https://github.com/KKKKeybird/AstrCopy"
  url "https://github.com/KKKKeybird/AstrCopy/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "fd571571fb213920dfdf1269f32a979b466d8d5071402cec88493d6229952730"
  license "MIT"

  depends_on xcode: ["26.0", :build]
  depends_on macos: :sonoma

  def install
    inreplace "scripts/build.sh" do |s|
      # Homebrew already sandboxes the build. The system Observation macro
      # cannot create a second sandbox inside it (same as std_swift_args).
      s.gsub! "xcrun swiftc -target", "xcrun swiftc -disable-sandbox -target"
      # Keep -O but avoid the whole-module IRGen crash on the macOS 26 runner.
      s.gsub! "-O -whole-module-optimization", "-O"
    end

    # Keep About's upgrade hint on the same channel as this installation.
    inreplace "Sources/AstrCopy/UI/PreferencesView.swift",
              "brew upgrade --cask KKKKeybird/tap/astrcopy",
              "brew upgrade --formula KKKKeybird/tap/astrcopy-source"

    ENV["UNIVERSAL"] = "0"
    ENV["CONFIGURATION"] = "release"
    ENV["SIGN_IDENTITY"] = "-"
    Dir.mktmpdir("astrcopy-source-", "/private/tmp") do |dir|
      ENV["SAFECOPY_BUILD_DIR"] = dir
      system "scripts/build.sh"
      libexec.install "#{dir}/AstrCopy.app"
    end

    (bin/"astrcopy-source").write <<~SH
      #!/bin/sh
      app="#{opt_libexec}/AstrCopy.app"
      case "$*" in
        "") exec /usr/bin/open "$app" ;;
        --reveal) exec /usr/bin/open -R "$app" ;;
        --version) exec /usr/bin/plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist" ;;
        *) echo "Usage: astrcopy-source [--reveal | --version]" >&2; exit 2 ;;
      esac
    SH
  end

  def caveats
    <<~EOS
      Run astrcopy-source to launch, or astrcopy-source --reveal to show the app in Finder.
      This local build shares its Finder service, tasks and preferences with the cask.
      Use one installation at a time. Quit AstrCopy from the menu bar before upgrading.
      Upgrade with brew upgrade --formula KKKKeybird/tap/astrcopy-source.
    EOS
  end

  test do
    app = libexec/"AstrCopy.app"
    assert_equal version.to_s, shell_output("#{bin}/astrcopy-source --version").strip
    plist = app/"Contents/Info.plist"
    assert_equal "prepareCopy", shell_output("/usr/bin/plutil -extract NSServices.0.NSMessage raw #{plist}").strip
    system "/usr/bin/codesign", "--verify", "--deep", "--strict", app
  end
end
