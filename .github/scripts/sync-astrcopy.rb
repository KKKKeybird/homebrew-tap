# frozen_string_literal: true

require "digest"
require "json"
require "open3"

# Keep both install methods on the same stable version without replacing published hashes.
module AstrCopySync
  VERSION = /\A(\d+)\.(\d+)\.(\d+)(?:-beta\.(\d+))?\z/
  SOURCE_BASE = "https://github.com/KKKKeybird/AstrCopy/archive/refs/tags/v"
  SOURCE_URL = /^  url "#{Regexp.escape(SOURCE_BASE)}(\d+\.\d+\.\d+)\.tar\.gz"$/
  WARNING = <<~TEXT.lines.map { |line| "    #{line}" }.join
    This build uses an ad-hoc signature without Apple notarization.
    首次打开若提示无法验证开发者，请先核对来源。确认可信后，可在
    系统设置 > 隐私与安全性 中为 AstrCopy 选择“仍要打开”。
    若提示软件已损坏或含恶意软件，请停止安装。详见 https://support.apple.com/zh-cn/102445
  TEXT

  def self.key(version)
    match = VERSION.match(version)
    raise "Unsupported version" unless match

    [*match.captures.first(3).map(&:to_i), match[4] ? 0 : 1, match[4].to_i]
  end

  def self.latest(releases)
    candidates = releases.map do |release|
      next if release["draft"] || !release["tag_name"].to_s.start_with?("v")

      version = release["tag_name"].delete_prefix("v")
      next unless VERSION.match?(version)
      next if release["prerelease"] || version.include?("-beta.")

      [version, release.fetch("assets")]
    end
    version, assets = candidates.compact.max_by { |v, _| key(v) }
    raise "No stable release found" unless version
    [version, assets]
  end

  def self.update(text, releases)
    version, assets = latest(releases)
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
    result = result.sub(WARNING, "")
    result = result.sub("  EOS\n", WARNING + "  EOS\n") if template.end_with?("-adhoc.zip")
    raise "Unrecognized cask format" unless result.include?(template) && result.include?(sha)
    raise "Asset changed at the same version" if current == version && text != result

    result
  end

  def self.download_digest(url)
    data, _, status = Open3.capture3("curl", "--proto", "=https", "-fsSL", "--max-time", "120", url, binmode: true)
    raise "Failed to download source archive" unless status.success? && data.start_with?("\x1F\x8B".b)

    Digest::SHA256.hexdigest(data)
  end

  def self.update_source(text, releases)
    version, = latest(releases)
    current = text[SOURCE_URL, 1]
    raise "Unrecognized source formula" unless current && text.match?(/^  sha256 "[0-9a-f]{64}"$/)
    return text if (key(version) <=> key(current)) <= 0

    url = "#{SOURCE_BASE}#{version}.tar.gz"
    digest = block_given? ? yield(url) : download_digest(url)
    raise "Invalid source digest" unless /\A[0-9a-f]{64}\z/.match?(digest)

    text.sub(SOURCE_URL, %(  url "#{url}")).sub(/^  sha256 ".*"$/, %(  sha256 "#{digest}"))
  end
end

if $PROGRAM_NAME == __FILE__
  releases = JSON.parse(STDIN.read)
  cask = "Casks/astrcopy.rb"
  formula = "Formula/astrcopy-source.rb"
  old_cask = File.read(cask)
  old_formula = File.read(formula)
  new_cask = AstrCopySync.update(old_cask, releases)
  new_formula = AstrCopySync.update_source(old_formula, releases)
  version = new_cask[/^  version "([^"]+)"$/, 1]
  abort "AstrCopy versions disagree" unless version && version == new_formula[AstrCopySync::SOURCE_URL, 1]

  File.write(cask, new_cask) if new_cask != old_cask
  File.write(formula, new_formula) if new_formula != old_formula
  puts "AstrCopy cask and source formula: #{version}"
end
