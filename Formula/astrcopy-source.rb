class AstrcopySource < Formula
  desc "Build the AstrCopy Finder file transfer app locally from source"
  homepage "https://github.com/KKKKeybird/AstrCopy"
  url "https://github.com/KKKKeybird/AstrCopy/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "fd571571fb213920dfdf1269f32a979b466d8d5071402cec88493d6229952730"
  license "MIT"

  depends_on xcode: ["26.0", :build]
  depends_on macos: :sonoma

  # Backport AstrCopy's Swift 6.3 fix for the parallelism picker to 1.0.0 only.
  patch :DATA if version.to_s == "1.0.0"

  def install
    # Homebrew already sandboxes the build. The system Observation macro
    # cannot create a second sandbox inside it (same as std_swift_args).
    inreplace "scripts/build.sh", "xcrun swiftc -target", "xcrun swiftc -disable-sandbox -target"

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

__END__
diff --git a/Sources/AstrCopy/UI/PreferencesView.swift b/Sources/AstrCopy/UI/PreferencesView.swift
index bce0d31..a4d1fa0 100644
--- a/Sources/AstrCopy/UI/PreferencesView.swift
+++ b/Sources/AstrCopy/UI/PreferencesView.swift
@@ -22,3 +22,3 @@ struct PreferencesView: View {
                 Section {
-                    Picker("同时运行", selection: Binding(get: { board.parallelism }, set: board.setParallelism)) {
+                    Picker("同时运行", selection: $board.parallelism) {
                         ForEach(1...4, id: \.self) { n in Text("\(n) 个任务").tag(n) }
@@ -34,3 +34,3 @@ struct PreferencesView: View {
                             board.defaults = Preferences()
-                            board.setParallelism(2)
+                            board.parallelism = 2
                         }
diff --git a/Sources/AstrCopy/UI/Workspace.swift b/Sources/AstrCopy/UI/Workspace.swift
index 0b1882a..8b1a0db 100644
--- a/Sources/AstrCopy/UI/Workspace.swift
+++ b/Sources/AstrCopy/UI/Workspace.swift
@@ -10,3 +10,11 @@ final class Workspace {
     var running: Session? { active.first }
-    private(set) var parallelism: Int
+    private var workerLimit: Int
+    var parallelism: Int {
+        get { workerLimit }
+        set {
+            workerLimit = min(4, max(1, newValue))
+            preferences.set(workerLimit, forKey: "parallelism")
+            runNext()
+        }
+    }
     private(set) var cleaning: Session?
@@ -68,3 +76,3 @@ final class Workspace {
         let count = preferences.integer(forKey: "parallelism")
-        parallelism = (1...4).contains(count) ? count : 2
+        workerLimit = (1...4).contains(count) ? count : 2
         recent = initial.rememberTargets ? (preferences.stringArray(forKey: "recent") ?? []) : []
@@ -162,8 +170,2 @@ final class Workspace {

-    func setParallelism(_ count: Int) {
-        parallelism = min(4, max(1, count))
-        preferences.set(parallelism, forKey: "parallelism")
-        runNext()
-    }
-
     func pauseAll() {
