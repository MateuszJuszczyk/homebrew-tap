# frozen_string_literal: true

require "download_strategy"
require "json"
require "net/http"
require "uri"

# Downloads release assets from a private GitHub repository using HOMEBREW_GITHUB_API_TOKEN.
class GitHubPrivateRepositoryReleaseDownloadStrategy < CurlDownloadStrategy
  def initialize(url, name, version, **meta)
    super
    parse_url_pattern
  end

  def parse_url_pattern
    url_pattern = %r{https://github\.com/([^/]+)/([^/]+)/releases/download/([^/]+)/(\S+)}
    raise CurlDownloadStrategyError.new(url, "Invalid GitHub release URL: #{url}") unless url =~ url_pattern

    @owner = Regexp.last_match(1)
    @repo = Regexp.last_match(2)
    @tag = Regexp.last_match(3)
    @filename = Regexp.last_match(4)
  end

  private

  def resolve_url_basename_time_file_size(url, timeout: nil)
    [url, @filename, nil, nil, nil, false]
  end

  def github_token
    token = ENV["HOMEBREW_GITHUB_API_TOKEN"].to_s.strip
    if token.empty?
      gh_bin = %w[/opt/homebrew/bin/gh /usr/local/bin/gh].find { |p| File.executable?(p) }
      token = IO.popen([gh_bin, "auth", "token"], err: File::NULL, &:read).to_s.strip if gh_bin
    end
    if token.empty?
      raise CurlDownloadStrategyError.new(
        url,
        "Missing GitHub token for private release. Run with:\n  HOMEBREW_GITHUB_API_TOKEN=\"$(gh auth token)\" brew install --cask MateuszJuszczyk/tap/panecord",
      )
    end
    token
  end

  def api_get(uri_str, token, accept:)
    uri = URI(uri_str)
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    req = Net::HTTP::Get.new(uri)
    req["Authorization"] = "Bearer #{token}"
    req["Accept"] = accept
    req["User-Agent"] = "Homebrew-PaneCord-Tap"
    http.request(req)
  end

  def signed_asset_url(token)
    rel_res = api_get(
      "https://api.github.com/repos/#{@owner}/#{@repo}/releases/tags/#{@tag}",
      token,
      accept: "application/vnd.github+json",
    )
    unless rel_res.is_a?(Net::HTTPSuccess)
      raise CurlDownloadStrategyError.new(url, "GitHub API error #{rel_res.code} fetching release #{@tag}")
    end

    release = JSON.parse(rel_res.body)
    asset = Array(release["assets"]).find { |a| a["name"] == @filename }
    raise CurlDownloadStrategyError.new(url, "Asset #{@filename} not found in release #{@tag}") unless asset

    # Request the octet-stream asset without auto-following so Authorization is never leaked to S3.
    dl_res = api_get(asset["url"], token, accept: "application/octet-stream")
    if dl_res.is_a?(Net::HTTPRedirection) && dl_res["location"]
      dl_res["location"]
    else
      raise CurlDownloadStrategyError.new(url, "Expected redirect from GitHub asset API, got #{dl_res.code}")
    end
  end

  def _fetch(url:, resolved_url:, timeout:)
    token = github_token
    signed = signed_asset_url(token)
    curl_download(signed, to: temporary_path, timeout:)
  end
end
