# frozen_string_literal: true

require_relative "../.github/scripts/sync-astrcopy"

def release(version, kind = "universal-adhoc")
  name = "AstrCopy-#{version}-#{kind}.zip"
  asset = {
    "name" => name, "state" => "uploaded", "digest" => "sha256:" + "f" * 64,
    "browser_download_url" => "https://github.com/KKKKeybird/AstrCopy/releases/download/v#{version}/#{name}"
  }
  { "tag_name" => "v#{version}", "prerelease" => version.include?("-beta."), "assets" => [asset] }
end

def rejects(message)
  yield
  raise "Accepted invalid input"
rescue RuntimeError => e
  raise unless e.message == message
end

old = File.read(File.expand_path("../Casks/astrcopy.rb", __dir__)).sub(/^  version ".*"$/, '  version "0.5.0-beta.1"')
stable = release("1.0.0")
ignore = [
  release("1.1.0-beta.9"), release("1.1.0-beta.10").merge("prerelease" => false),
  release("1.2.0").merge("draft" => true), release("1.3.0").merge("prerelease" => true)
]
rejects("No stable release found") { AstrCopySync.update(old, ignore) }
first = AstrCopySync.update(old, [stable, *ignore])
raise unless first.include?('version "1.0.0"') && first.include?("ad-hoc signature")
raise unless AstrCopySync.update(first, [stable, *ignore]) == first
raise unless AstrCopySync.update(first, [release("0.9.9")]) == first
signed = AstrCopySync.update(first, [release("1.0.1", "universal"), stable, *ignore])
raise unless signed.include?('version "1.0.1"') && !signed.include?("ad-hoc signature")
bad = release("1.0.2")
bad["assets"].first["browser_download_url"] = "https://example.org/file.zip"
rejects("Missing or invalid universal ZIP") { AstrCopySync.update(first, [bad]) }
stable["assets"].first["digest"] = "sha256:" + "a" * 64
rejects("Asset changed at the same version") { AstrCopySync.update(first, [stable]) }
stable["assets"].first["digest"] = "invalid"
rejects("Invalid digest") { AstrCopySync.update(old, [stable]) }
puts "AstrCopy stable release tests passed."
