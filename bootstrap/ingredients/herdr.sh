# Herdr TUI, the terminal agent multiplexer (https://herdr.dev), into ~/.local/bin
export PATH="$HOME/.local/bin:$PATH"
if command -v herdr > /dev/null; then
  ok "herdr already installed: $(command -v herdr)"
else
  # The official installer: a checksum-verified binary for this OS and CPU.
  curl -fsSL https://herdr.dev/install.sh | sh
fi
