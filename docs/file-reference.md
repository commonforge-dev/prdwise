# prdwise File Reference

Complete reference for all prdwise files and their purposes.

## Setup

| File | Purpose |
|------|---------|
| `setup.sh` | Interactive setup script for new projects |
| `defaults/` | User overrides for templates; tech stack per profile in `defaults/<profile>/tech-stack.md` (survives `git pull`) |
| `credits.md` | Attribution for adapted work |
| `docs/enable-adrs.md` | Add ADR support to existing projects |
| `docs/enable-learning-mode.md` | Turn on coaching-first learning mode for new projects |

## Profiles

Project type profiles that customize categories, PRD sections, and task fields.

| Profile | Use Case |
|---------|----------|
| `profiles/technical/` | Software, APIs, infrastructure |
| `profiles/writing/` | Articles, content, documentation |
| `profiles/business/` | Operations, marketing, processes |

Each profile contains: `next-ids.md`, `prd-sections.md`, `task-fields.md`, `index-sections.md`, `tech-stack-template.md` (template for `docs/tech-stack.md`; overridden by `defaults/<profile>/tech-stack.md`)

## Core - Task Management

| File | Purpose |
|------|---------|
| `agent-task-rules.md` | Terse task rules for agents - symlink or copy |
| `agent-entry.md` | Trigger routing, plan detection and workflow pointers; read from the agent instructions pointer, never copied |
| `task-management-guide.md` | Full explanation with rationale |
| `templates/AGENT-INSTRUCTIONS-template.md` | Template for project's CLAUDE.md |
| `learn-technical.md` | Coaching-first rules for learning mode (technical projects) |
| `learn-writing.md` | Coaching-first rules for learning mode (writing projects) |

## Core - Development

| File | Purpose |
|------|---------|
| `create-prd.md` | Agent instructions for product/project planning |
| `create-task.md` | Agent instructions for individual feature/task creation |
| `task-checklist.md` | Numbered checks a sound task detail meets; used when writing and when reviewing tasks |
| `research-task.md` | Agent instructions for researching upcoming tasks — safe to run in parallel with ongoing implementation |
| `architect-task.md` | Agent instructions for pre-implementation architectural review — edits task fields in place for fixable gaps, surfaces blockers otherwise |
| `prep-task.md` | Thin wrapper: runs architect-task then research-task on the same task, with a gate that stops on blockers; records reasoning demand for technical tasks and conditionally applies required implementation readiness |
| `technical-prep-readiness.md` | Framework-path policy used conditionally by technical prep when implementation-readiness packets are required; never copied into projects |
| `reasoning-effort-map.md` | Maps vendor-neutral reasoning demand (light/standard/deep) and packet evidence to implementation effort without conflating the two tiers |
| `create-adr.md` | Agent instructions for ADR creation |
| `generate-tasks.md` | Agent instructions for breaking PRD into tasks |
| `templates/phases-template.md` | Template for multi-phase work (use when 5+ tasks with dependencies) |

## Content Creation

| File | Purpose |
|------|---------|
| `create-article.md` | Agent instructions for article planning (populates the task file; no separate brief) |

## Specialized Workflows

| File | Purpose |
|------|---------|
| `workflows/debugging-workflow.md` | Systematic debugging methodology |
| `workflows/data-analysis-workflow.md` | Data analysis and reporting methodology |
| `workflows/visualization-workflow.md` | Diagram and visualization methodology |

## Standards & Templates

| File | Purpose |
|------|---------|
| `standards.md` | Spec-first workflow and guidelines |
| `templates/adr-template.md` | Architecture Decision Record template |
| `templates/caveman.md` | Terse output rules; appended to agent instructions when caveman mode selected during setup |

## Scripts

| File | Purpose |
|------|---------|
| `scripts/T` | Task management CLI - list, view, edit tasks from terminal |

### Adding Scripts to PATH

**Bash** (`~/.bashrc`):
```bash
export PATH="$PATH:$HOME/.prdwise/scripts"
```

**Zsh** (`~/.zshrc`):
```zsh
path+=("$HOME/.prdwise/scripts")
```

**direnv** (project `.envrc`):
```bash
PATH_add ~/.prdwise/scripts
```

After setup, run `T h` from any prdwise project to see available commands.

### Editor Configuration

The `T` script uses `$VISUAL`, then `$EDITOR`, then `vi`. To use a graphical editor:

```bash
export VISUAL=gvim    # or: code, subl, etc.
```
