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

# MacPorts ships a .pkg per macOS release; building from source works on any of
# them, and needs only the Xcode Command Line Tools.
if ! xcode-select -p > /dev/null 2>&1; then
  xcode-select --install || true
  die "install the Xcode Command Line Tools from the dialog that opened, then rerun"
fi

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
