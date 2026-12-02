# GUI apps: Homebrew casks, or Installomator with --intel (macOS)
require_macos

if ! intel_setup; then
  casks=(
    1password alfred authy docker dropbox firefox
    google-chrome google-drive iterm2 kindle sketch skitch
    spectacle spotify sublime-text xquartz
  )
  brew_install --cask "${casks[@]}"
  exit 0
fi

# The same apps by Installomator label. Rectangle replaces Spectacle, which is
# unmaintained; Authy desktop and Skitch are discontinued.
apps=(
  1password8 alfred docker dropbox firefox
  googlechrome googledrive iterm2 sketch rectangle
  spotify sublimetext xquartz
)
installomator_install "${apps[@]}"
warn "Install Kindle from the Mac App Store; Installomator can't"
