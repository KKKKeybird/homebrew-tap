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
raise unless first.include?("仍要打开")
raise unless AstrCopySync.update(first, [stable, *ignore]) == first
raise unless AstrCopySync.update(first, [release("0.9.9")]) == first
signed = AstrCopySync.update(first, [release("1.0.1", "universal"), stable, *ignore])
raise unless signed.include?('version "1.0.1"') && !signed.include?("ad-hoc signature")
raise if signed.include?("仍要打开")
restored = AstrCopySync.update(signed, [release("1.0.2")])
raise unless restored.scan("仍要打开").length == 1

formula = File.read(File.expand_path("../Formula/astrcopy-source.rb", __dir__))
fixture = formula.sub(AstrCopySync::SOURCE_URL, %(  url "#{AstrCopySync::SOURCE_BASE}1.0.0.tar.gz"))
rejects("No stable release found") { AstrCopySync.update_source(fixture, ignore) }
raise unless AstrCopySync.update_source(fixture, [stable, *ignore]) { raise "Refetched same version" } == fixture
raise unless AstrCopySync.update_source(fixture, [release("0.9.9")]) { raise "Downgrade" } == fixture
updated = AstrCopySync.update_source(fixture, [release("1.0.1"), stable, *ignore]) do |url|
  raise unless url == "https://github.com/KKKKeybird/AstrCopy/archive/refs/tags/v1.0.1.tar.gz"
  "b" * 64
end
raise unless updated[AstrCopySync::SOURCE_URL, 1] == "1.0.1" && updated.include?('sha256 "' + "b" * 64 + '"')
rejects("Invalid source digest") { AstrCopySync.update_source(fixture, [release("1.0.1")]) { "invalid" } }
rejects("Unrecognized source formula") { AstrCopySync.update_source(fixture.gsub("github.com", "example.org"), [stable]) }
bad = release("1.0.2")
bad["assets"].first["browser_download_url"] = "https://example.org/file.zip"
rejects("Missing or invalid universal ZIP") { AstrCopySync.update(first, [bad]) }
stable["assets"].first["digest"] = "sha256:" + "a" * 64
rejects("Asset changed at the same version") { AstrCopySync.update(first, [stable]) }
stable["assets"].first["digest"] = "invalid"
rejects("Invalid digest") { AstrCopySync.update(old, [stable]) }
puts "AstrCopy stable release tests passed."
