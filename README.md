# dotfiles

Personal configuration, kept in one repository.

| Directory | Contents |
| --- | --- |
| [`zsh/`](./zsh) | `.zshrc` and the `natan` Oh My Zsh theme |
| [`claude-code/`](./claude-code) | Claude Code instructions, agents, skills and settings |

## Install

Requires `git`, `zsh` and `jq` (used by the Claude Code statusline).

```bash
git clone <this-repo-url> ~/Projetos/dotfiles
~/Projetos/dotfiles/install.sh
```

The script clones Oh My Zsh and the third-party plugins when missing, then
symlinks the files into `$HOME`. Files it would replace are moved to
`~/.dotfiles-backup/`. Keep the clone where it is: moving it breaks the links.

Edits to linked files apply to the machine directly. Rerun the script after
adding an agent or a skill.

Do not commit secrets or shell history.

## License

Apache 2.0, see [`LICENSE`](./LICENSE).
