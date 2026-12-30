# kstack

My personal, minimal stack of AI coding skills and engineering workflows.

## Philosophy

- **Curated, not comprehensive.** Only tools and skills I actively use stay here. No kitchen-sink prompt packs.
- **Upstream-first.** External skills are declared in [`stack.json`](./stack.json) and synced via `npx skills` rather than copy-pasted, so upstream improvements flow in cleanly as models evolve.
- **Explicit lifecycle.** Experiments incubate in [`in-progress/`](./in-progress/). Skills that stop pulling their weight move to [`deprecated/`](./deprecated/) with a short note on why they were dropped.

## Active Skills

| Skill | Source | Purpose |
|---|---|---|
| `ste` | [`skills/ste`](./skills/ste/SKILL.md) (original) | Format responses in ASD-STE100 (Simplified Technical English) |
| `unslop` | [cursor/plugins (pstack)](https://github.com/cursor/plugins/tree/main/pstack) | Strip AI writing tells and filler from prose |
| `ketchup` | [cursor/plugins (pstack)](https://github.com/cursor/plugins/tree/main/pstack) | Summarize session progress and pending decisions cleanly |
| `grilling` | [mattpocock/skills](https://github.com/mattpocock/skills) | Design-tree interview engine to eliminate unstated assumptions |
| `grill-me` | [mattpocock/skills](https://github.com/mattpocock/skills) | Stateless chat wrapper around `grilling` |
| `grill-with-docs` | [mattpocock/skills](https://github.com/mattpocock/skills) | Stateful `grilling` that captures ADRs and glossary entries |
| `improve-codebase-architecture` | [mattpocock/skills](https://github.com/mattpocock/skills) | Audit a codebase for deepening opportunities and grill through fixes |
| `herdr-core` | [herdrdev/herdr-core](https://github.com/herdrdev/herdr-core) | Manage persistent background tasks, terminals, and multi-agent coordination via `hc` |
| `herdr` | [herdrdev/herdr](https://github.com/herdrdev/herdr) | Control Herdr panes, tabs, workspaces, and agent sessions |

## Usage

Requires Node.js (`npx`). Installs globally into `~/.agents/skills` (used by Antigravity and other `.agents/skills`-compatible agents).

```bash
# Preview what will run
./scripts/sync.sh --dry-run install

# Install all active skills from stack.json (plus local skills in ./skills)
./scripts/sync.sh install

# Update all tracked skills from upstream
./scripts/sync.sh update

# Remove deprecated skills listed in stack.json
./scripts/sync.sh prune

# List globally installed skills
./scripts/sync.sh list
```

Target another agent harness explicitly with `-a`:

```bash
./scripts/sync.sh -a claude-code install
```

Install original skills from [`skills/`](./skills/) directly without cloning:

```bash
npx skills add Kepard/kstack
```

## Layout

```text
kstack/
├── stack.json          # Declarative manifest of active & deprecated external skills
├── scripts/sync.sh     # Thin CLI wrapping `npx skills` (install, update, prune, list)
├── skills/             # Original skills authored here (auto-discovered by `npx skills`)
├── in-progress/        # Incubating skills and workflow experiments
└── deprecated/         # Retired skills and why they were dropped
```

## Learning Radar

Areas and tools I am actively exploring before deciding whether they earn a permanent spot in `stack.json`:

- **[github/spec-kit](https://github.com/github/spec-kit)** — Spec-Driven Development (`specify` CLI) for structured spec -> plan -> task execution.
- **Focus areas** — Agent harnesses and execution pipelines, software factories, and high-load service scalability.
