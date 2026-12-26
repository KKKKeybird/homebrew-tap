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

old = File.read(File.expand_path("../Casks/astrcopy.rb", __dir__)).sub(/^  version ".*"$/, '  version "0.3.0"')
b = release("0.4.0-beta.10")
beta = AstrCopySync.update(old, [b, release("0.4.0-beta.9"), release("1.0.0").merge("draft" => true)])
raise unless beta.include?('version "0.4.0-beta.10"') && beta.include?("ad-hoc signature")
raise unless AstrCopySync.update(beta, [b]) == beta
raise unless AstrCopySync.update(beta, [release("0.3.9")]) == beta
stable = AstrCopySync.update(beta, [release("0.4.0", "universal"), b])
raise unless stable.include?('version "0.4.0"') && !stable.include?("ad-hoc signature")
bad = release("0.5.0")
bad["assets"].first["browser_download_url"] = "https://example.org/file.zip"
rejects("Missing or invalid universal ZIP") { AstrCopySync.update(old, [bad]) }
b["assets"].first["digest"] = "sha256:" + "a" * 64
rejects("Asset changed at the same version") { AstrCopySync.update(beta, [b]) }
b["assets"].first["digest"] = "invalid"
rejects("Invalid digest") { AstrCopySync.update(old, [b]) }
puts "AstrCopy release tests passed."
