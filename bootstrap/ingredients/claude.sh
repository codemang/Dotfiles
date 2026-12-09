# Install Claude Code (native installer) and link its settings from this repo
# The native installer puts claude in ~/.local/bin and keeps it auto-updated, on
# macOS and Linux alike.
export PATH="$HOME/.local/bin:$PATH"
if command -v claude > /dev/null; then
  ok "claude already installed: $(claude --version 2> /dev/null || echo unknown version)"
else
  curl -fsSL https://claude.ai/install.sh | bash
  command -v claude > /dev/null || die "claude installer ran but claude isn't on PATH"
  ok "claude installed: $(claude --version)"
fi

# Settings Claude writes (like /config changes) land in the repo, to commit or discard.
link dotfiles/claude/settings.json ~/.claude/settings.json

# Global instructions and personal skills. Edits made through ~/.claude land in the repo.
link dotfiles/claude/CLAUDE.md ~/.claude/CLAUDE.md
link dotfiles/claude/instructions ~/.claude/instructions
for skill in improve-code address-pr-feedback; do
  link "dotfiles/claude/skills/$skill" "$HOME/.claude/skills/$skill"
done
