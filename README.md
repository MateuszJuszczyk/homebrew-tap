# PaneCord Homebrew Tap (Private)

Private Homebrew tap for **PaneCord** (`macOS 26+`, Apple Silicon).

## Install (while private)

Requires GitHub access to both private repositories (via `gh auth login` or `HOMEBREW_GITHUB_API_TOKEN`).

```sh
brew tap mateuszjuszczyk/tap https://github.com/MateuszJuszczyk/homebrew-tap.git
brew trust mateuszjuszczyk/tap
brew install --cask mateuszjuszczyk/tap/panecord
```

If you don't use GitHub CLI (`gh`), pass a token with `repo` scope:

```sh
HOMEBREW_GITHUB_API_TOKEN="<your-github-token>" brew install --cask mateuszjuszczyk/tap/panecord
```

If macOS Gatekeeper blocks the ad-hoc signed build:

```sh
xattr -dr com.apple.quarantine /Applications/PaneCord.app
```

## Upgrade

```sh
brew upgrade --cask panecord
```

## Going public later

Once `MateuszJuszczyk/PaneCord` and `MateuszJuszczyk/homebrew-tap` are public:
1. Remove `require_relative "../lib/private_release_strategy"` and `using: GitHubPrivateRepositoryReleaseDownloadStrategy` from `Casks/panecord.rb` (and delete `lib/private_release_strategy.rb`).
2. Users can then run simply: `brew install --cask MateuszJuszczyk/tap/panecord`.
