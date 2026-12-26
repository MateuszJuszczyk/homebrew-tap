# frozen_string_literal: true

cask "panecord" do
  version "0.2.0-beta.1"
  sha256 "521d511f1b462cc93b0b894ca207bda178e76189fa3f1cfec132d47dd8d866b2"

  url "https://github.com/MateuszJuszczyk/PaneCord/releases/download/v#{version}/PaneCord-#{version}-macOS-arm64.zip"
  name "PaneCord"
  desc "Unofficial Discord client"
  homepage "https://github.com/MateuszJuszczyk/PaneCord"

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :tahoe

  app "PaneCord.app"

  zap trash: [
    "~/Library/Application Support/PaneCord",
    "~/Library/Caches/app.panecord.PaneCord",
    "~/Library/Caches/PaneCord",
    "~/Library/HTTPStorages/app.panecord.PaneCord",
    "~/Library/HTTPStorages/app.panecord.PaneCord.binarycookies",
    "~/Library/Preferences/app.panecord.PaneCord.plist",
  ]

  caveats <<~EOS
    PaneCord is signed but not notarized by Apple.
    Try opening PaneCord once. If macOS blocks it, go to System Settings >
    Privacy & Security, click Open Anyway for PaneCord and confirm.
  EOS
end
