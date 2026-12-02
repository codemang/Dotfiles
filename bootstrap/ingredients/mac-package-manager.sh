# Homebrew, or MacPorts with --intel (macOS)
require_macos

if ! intel_setup; then
  if command -v brew > /dev/null; then
    ok "Homebrew already installed"
  else
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
  exit 0
fi

if command -v port > /dev/null; then
  ok "MacPorts already installed: $(port version)"
  exit 0
fi

# Install the Xcode Command Line Tools without the GUI dialog, the way Homebrew's
# installer does: this marker file makes softwareupdate list them. Where it
# doesn't, fall back to the dialog and wait for it to finish.
install_command_line_tools() {
  local marker=/tmp/.com.apple.dt.CommandLineTools.installondemand.in-progress label
  touch "$marker"
  label=$(softwareupdate -l 2> /dev/null |
    grep -B 1 -E 'Command Line Tools' |
    awk -F'*' '/^ *\*/ {print $2}' |
    sed -e 's/^ *Label: //' -e 's/^ *//' |
    sort -V |
    tail -n 1)
  if [[ -n "$label" ]]; then
    echo "Installing $label"
    sudo softwareupdate -i "$label" --verbose || true
  fi
  rm -f "$marker"
  if ! xcode-select -p > /dev/null 2>&1; then
    warn "couldn't install the Command Line Tools silently; finish the dialog that opens"
    xcode-select --install || true
    until xcode-select -p > /dev/null 2>&1; do
      sleep 5
    done
  fi
  ok "Command Line Tools installed"
}

# MacPorts ships a .pkg per macOS release; building from source works on any of
# them, and needs only the Xcode Command Line Tools.
xcode-select -p > /dev/null 2>&1 || install_command_line_tools

version=$(curl -fsSL https://api.github.com/repos/macports/macports-base/releases/latest |
  sed -n 's/.*"tag_name": *"v\([^"]*\)".*/\1/p')
[[ -n "$version" ]] || die "couldn't find the latest MacPorts version"

build_dir=$(mktemp -d)
trap 'rm -rf "$build_dir"' EXIT
curl -fsSL "https://github.com/macports/macports-base/releases/download/v$version/MacPorts-$version.tar.bz2" |
  tar xj -C "$build_dir" --strip-components=1
(
  cd "$build_dir"
  ./configure
  make -j"$(sysctl -n hw.ncpu)"
  sudo make install
)
# Fetch the ports tree, so `port install` has something to install from.
sudo port -N selfupdate
ok "MacPorts $version installed"
