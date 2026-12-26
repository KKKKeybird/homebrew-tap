# frozen_string_literal: true

require "json"

# The main cask follows stable releases only. Never republish the same version.
module AstrCopySync
  VERSION = /\A(\d+)\.(\d+)\.(\d+)(?:-beta\.(\d+))?\z/

  def self.key(version)
    match = VERSION.match(version)
    raise "Unsupported version" unless match

    [*match.captures.first(3).map(&:to_i), match[4] ? 0 : 1, match[4].to_i]
  end

  def self.update(text, releases)
    candidates = releases.map do |release|
      next if release["draft"] || !release["tag_name"].to_s.start_with?("v")

      version = release["tag_name"].delete_prefix("v")
      next unless VERSION.match?(version)
      next if release["prerelease"] || version.include?("-beta.")

      [version, release.fetch("assets")]
    end
    version, assets = candidates.compact.max_by { |v, _| key(v) }
    raise "No stable release found" unless version

    current = text.match(/^  version "([^"]+)"$/)[1]
    return text if (key(version) <=> key(current)).negative?

    base = "https://github.com/KKKKeybird/AstrCopy/releases/download/v#{version}/"
    names = ["universal", "universal-adhoc"].map { |kind| "AstrCopy-#{version}-#{kind}.zip" }
    asset = names.map { |name| assets.find { |a| a["name"] == name } }.compact.first
    raise "Missing or invalid universal ZIP" unless asset && asset["state"] == "uploaded" &&
      asset["browser_download_url"] == base + asset["name"]

    sha = asset.fetch("digest").to_s.delete_prefix("sha256:")
    raise "Invalid digest" unless /\A[0-9a-f]{64}\z/.match?(sha) && asset["digest"] == "sha256:#{sha}"

    template = asset["name"].sub(version, '#{version}')
    result = text.sub(/^  version ".*"$/, %(  version "#{version}"))
                 .sub(/^  sha256 ".*"$/, %(  sha256 "#{sha}"))
                 .sub(%r{^  url ".*"$}) { '  url "https://github.com/KKKKeybird/AstrCopy/releases/download/v#{version}/' + template + '"' }
    warning = "    This build uses an ad-hoc signature without Apple notarization.\n"
    result = result.lines.reject { |line| line == warning }.join
    result = result.sub("  EOS\n", warning + "  EOS\n") if template.end_with?("-adhoc.zip")
    raise "Unrecognized cask format" unless result.include?(template) && result.include?(sha)
    raise "Asset changed at the same version" if current == version && text != result

    result
  end
end

if $PROGRAM_NAME == __FILE__
  path = "Casks/astrcopy.rb"
  old = File.read(path)
  updated = AstrCopySync.update(old, JSON.parse(STDIN.read))
  File.write(path, updated) if updated != old
  puts updated.lines.grep(/^  version /).first
end
