# dotfiles

Personal configuration, kept in one repository.

| Directory | Contents |
| --- | --- |
| [`zsh/`](./zsh) | `.zshrc` and the `natan` Oh My Zsh theme |
| [`claude-code/`](./claude-code) | Claude Code instructions, agents, skills and settings |

## Install

Requires `git`, `zsh` and `jq` (used by the Claude Code statusline).
[`uv`](https://docs.astral.sh/uv/) and [`pyenv`](https://github.com/pyenv/pyenv)
are optional: the `.zshrc` enables `pyenv` only when it is installed, and `uv` is
only needed by the Blender skill (see below).

```bash
git clone <this-repo-url> ~/Projetos/dotfiles
~/Projetos/dotfiles/install.sh
```

The script clones Oh My Zsh and the third-party plugins when missing, then
symlinks the files into `$HOME`. Files it would replace are moved to
`~/.dotfiles-backup/`. Keep the clone where it is: moving it breaks the links.

Edits to linked files apply to the machine directly. Rerun the script after
adding an agent or a skill.

## What does not belong here

No secrets, shell history, or configuration specific to an employer or a
project. This repository is public: keep that kind of configuration out of the
files that are linked into `$HOME`, since a tool that appends to `~/.zshrc`
writes straight into this repo.

## Blender skill

`claude-code/skills/blender` expects the
[`blender-stylekit`](https://github.com/natansilva/blender-stylekit) package
installed in Blender's user modules folder. It is not part of `install.sh`: follow
that repository's README (`uv pip install --target <modules> ...`).

## License

Apache 2.0, see [`LICENSE`](./LICENSE).
