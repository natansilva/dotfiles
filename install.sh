#!/usr/bin/env bash
# Links the files in this repo into $HOME. Safe to run more than once.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
backup="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

# link <source> <destination>: anything that is not already a symlink is moved
# to the backup directory before being replaced.
link() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [[ -e "$dst" && ! -L "$dst" ]]; then
    local saved="$backup/${dst#"$HOME"/}"
    mkdir -p "$(dirname "$saved")"
    mv "$dst" "$saved"
    echo "backup: $dst -> $saved"
  fi
  ln -sfn "$src" "$dst"
}

# clone <url> <directory>: skipped when the directory already exists.
clone() {
  [[ -d "$2" ]] || git clone --depth 1 "$1" "$2"
}

install_zsh() {
  local omz="$HOME/.oh-my-zsh"
  local plugins="$omz/custom/plugins"

  clone https://github.com/ohmyzsh/ohmyzsh.git "$omz"
  clone https://github.com/zsh-users/zsh-autosuggestions.git "$plugins/zsh-autosuggestions"
  clone https://github.com/marlonrichert/zsh-autocomplete.git "$plugins/zsh-autocomplete"
  clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$plugins/zsh-syntax-highlighting"

  link "$repo/zsh/.zshrc" "$HOME/.zshrc"
  link "$repo/zsh/natan.zsh-theme" "$omz/custom/themes/natan.zsh-theme"
}

install_claude_code() {
  local src="$repo/claude-code" dst="$HOME/.claude" path

  link "$src/CLAUDE.md" "$dst/CLAUDE.md"
  for path in "$src"/agents/*.md; do link "$path" "$dst/agents/$(basename "$path")"; done
  for path in "$src"/skills/*/; do link "${path%/}" "$dst/skills/$(basename "$path")"; done
  link "$src/settings/catppuccin-macchiato.json" "$dst/themes/catppuccin-macchiato.json"
  link "$src/settings/statusline-command.sh" "$dst/statusline-command.sh"

  # Claude Code rewrites settings.json at runtime, so it is copied, not linked.
  [[ -e "$dst/settings.json" ]] || cp "$src/settings/settings.json" "$dst/settings.json"
}

install_zsh
install_claude_code
echo "done"
