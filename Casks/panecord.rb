require_relative "../lib/private_release_strategy"

cask "panecord" do
  version "0.1.0"
  sha256 "2183a4567ac4bd83422cb40720e65523aaaa21fbf530ef9fe059be888863e695"

  url "https://github.com/MateuszJuszczyk/PaneCord/releases/download/v#{version}/PaneCord-#{version}-arm64.dmg",
      using: GitHubPrivateRepositoryReleaseDownloadStrategy
  name "PaneCord"
  desc "Free, open-source native macOS Discord client built with SwiftUI, AppKit, and Rust"
  homepage "https://panecord.app/"

  depends_on arch: :arm64
  depends_on macos: ">= :tahoe"

  app "PaneCord.app"

  zap trash: [
    "~/Library/Application Support/app.panecord.PaneCord",
    "~/Library/Caches/app.panecord.PaneCord",
    "~/Library/Preferences/app.panecord.PaneCord.plist",
  ]

  caveats <<~EOS
    PaneCord v#{version} is ad-hoc signed (not yet Apple notarized).
    If macOS Gatekeeper blocks launch, remove the quarantine attribute:
      xattr -dr com.apple.quarantine /Applications/PaneCord.app
  EOS
end
