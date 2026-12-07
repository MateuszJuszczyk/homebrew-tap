# PaneCord Homebrew Tap (Private)

Private Homebrew tap for **PaneCord** (`macOS 26+`, Apple Silicon).

## Install (while private)

```sh
brew tap MateuszJuszczyk/tap https://github.com/MateuszJuszczyk/homebrew-tap.git
HOMEBREW_GITHUB_API_TOKEN="$(gh auth token)" brew install --cask MateuszJuszczyk/tap/panecord
```

If macOS Gatekeeper blocks the ad-hoc signed build:

```sh
xattr -dr com.apple.quarantine /Applications/PaneCord.app
```

## Upgrade

```sh
HOMEBREW_GITHUB_API_TOKEN="$(gh auth token)" brew upgrade --cask panecord
```

## Going public later

Once `MateuszJuszczyk/PaneCord` and `MateuszJuszczyk/homebrew-tap` are public:
1. Remove `require_relative "../lib/private_release_strategy"` and `using: GitHubPrivateRepositoryReleaseDownloadStrategy` from `Casks/panecord.rb` (and delete `lib/private_release_strategy.rb`).
2. Users can then run simply: `brew install --cask MateuszJuszczyk/tap/panecord`.
