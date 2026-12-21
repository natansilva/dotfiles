# claude-code

Personal [Claude Code](https://claude.com/claude-code) configuration: subagents,
skills, and settings that reproduce a **plan → execute → verify** workflow,
inspired by [oh-my-opencode](https://github.com/code-yeongyu/oh-my-opencode) /
opencode conventions, adapted to Claude Code's agent/skill system.

The core idea: trivial requests get handled directly, but anything that touches
multiple files or changes behavior in a non-obvious way goes through a written
plan (after `momus` argues against the idea, if it's still open), gets
critiqued by a dedicated review subagent before execution, and gets checked
against a completion checklist before being called "done." See
[`CLAUDE.md`](./CLAUDE.md) for the full instructions.

Subagents are named after figures from Greek mythology.

## What's in here

```md
.
├── CLAUDE.md                          # Global instructions loaded into every session
├── agents/                            # Custom subagents (user-level)
│   ├── athena.md                      # Looks up library/API docs, never edits code
│   ├── metis.md                       # Critiques plans before execution
│   ├── momus.md                       # Argues against an idea before it becomes a plan
│   ├── pythia.md                      # Read-only senior reviewer (architecture, security, quality)
│   └── talos.md                       # Runs the app/tests to verify behavior for real
├── skills/                            # Custom skills (user-level)
│   ├── review-work/SKILL.md           # Orchestrates a 5-front parallel review before a PR
│   ├── remove-ai-slops/SKILL.md       # Removes AI-slop patterns, regression-tested first
│   ├── record-decision/               # Writes a mini-RFC from the current conversation
│   │   ├── SKILL.md
│   │   └── template.md                # Section template for the decision doc
│   ├── godot/                         # Version-aware Godot work + headless verification
│   │   ├── SKILL.md
│   │   └── godot3-to-4.md             # Godot 3 → 4 rename table
│   └── blender/                       # Version-aware bpy scripting + Blender → Godot export
│       ├── SKILL.md
│       └── reference.md               # bpy breaks by version, glTF options, Godot import hints
└── settings/
    ├── settings.json                  # Permissions, statusline, theme, spinner verbs
    ├── catppuccin-macchiato.json      # Custom theme
    └── statusline-command.sh          # Statusline script (time, cwd, git branch, model, quota)
```

### Agents

| Agent | Model | Role |
| --- | --- | --- |
| `athena` | haiku | Researches official docs/changelogs for a library or API — read-only, no code edits |
| `metis` | opus | Reviews a plan for gaps, clarity, and scope creep before it's approved |
| `momus` | opus | Prosecutor: argues against a still-undecided idea, with evidence, before any plan is written |
| `pythia` | opus | Senior, read-only reviewer for architecture, debugging, security, and code quality decisions |
| `talos` | sonnet | Actually runs the app/test suite to verify behavior, instead of just reading code (also knows how to run Godot and Blender headless) |

### Skills

- **`review-work`** — post-implementation orchestrator. Fans out to `pythia`
  (goal/constraints, code quality, security), `talos` (practical QA), and a
  generic context-digging subagent, in parallel. All five fronts must pass.
- **`remove-ai-slops`** — cleans up AI-generated code smell (obvious comments,
  over-defensive code, needless abstraction, dead code, duplication, oversized
  files, etc.) in the current branch's diff. Locks behavior with regression
  tests *before* removing anything, then verifies with the project's own
  quality gates.
- **`record-decision`** — reviews the current conversation and writes a
  structured decision document (mini-RFC) to a directory you choose (it asks
  unless you name one when invoking it), grounded only in what was actually
  discussed and verified — never invents alternatives or a decision that
  didn't come up. Bundles a `template.md` for the section structure.
- **`godot`** — loaded when working in a Godot project. Pins the engine
  version from `project.godot` before writing code (so Godot 3 and 4 APIs
  never get mixed), covers GDScript 4 conventions and hand-editing
  `.tscn`/`.tres` safely, and verifies with `godot --headless --check-only`,
  GUT/gdUnit4, or `dotnet build`. Bundles a Godot 3 → 4 rename table.
- **`blender`** — loaded for bpy scripts, add-ons/extensions, and the
  Blender → Godot asset pipeline. Pins the Blender version first, prefers the
  data API over `bpy.ops`, runs scripts with `blender --background
  --python-exit-code 1`, and exports glTF with Godot import hints. Bundles a
  reference of bpy breaking changes by version.

### Settings

`settings/settings.json` sets:

- `permissions.defaultMode: "auto"` — tool calls run without a permission
  prompt. Review this before copying if you want a stricter default.
- A curated allow-list for read-only `git`/`jq` commands.
- Commit/PR attribution disabled.
- A statusline command (time · cwd · git branch+sync status · model · quota).
  It is invoked through `bash` explicitly, so it works regardless of the login
  shell (tested under fish).
- The `catppuccin-macchiato` custom theme.
- Portuguese-language "spinner verbs" (the words shown while Claude is
  working) — kept in Portuguese intentionally, since that's the author's
  first language; purely cosmetic, safe to delete or replace.

## Installing on a new machine

Claude Code reads **user-level** config from `~/.claude/`. Run
[`../install.sh`](../install.sh) to symlink each piece into place, so editing
the repo updates the machine directly. `settings.json` is copied only when
`~/.claude/settings.json` does not exist yet.

### Notes

- `settings.json` is **copied, not symlinked**: Claude Code rewrites it at
  runtime (`/config`, accepted permissions, etc.), and those changes shouldn't
  land in the repo unreviewed. Sync it back by hand when you want to keep a
  change.
- New agents or skills added to the repo need their symlink created (rerun
  `install.sh`); edits to existing ones apply immediately.
- `settings.json`'s `statusLine.command` is hardcoded to
  `bash ~/.claude/statusline-command.sh`. If you place the script elsewhere,
  update that path.
- The statusline script requires `jq`. Install it first
  (`brew install jq` / `apt install jq` / `pacman -S jq`).
- If you already have a `~/.claude/settings.json` or `~/.claude/CLAUDE.md`
  with your own content, merge by hand rather than overwriting — these files
  are opinionated (e.g. `defaultMode: "auto"`).

## License

Apache 2.0 — see [`LICENSE`](../LICENSE).
