# Quick Setup Guide

For experienced users who want to get started quickly.

## Prerequisites

- Git installed (`git --version`) - [installation guide](https://git-scm.com/downloads)
- prdwise cloned to `~/.prdwise/` or `./prdwise/`: `git clone https://github.com/commonforge-dev/prdwise.git ~/.prdwise`
- Project directory exists

## Run Setup

From your project directory:

```bash
# If installed to ~/.prdwise/
~/.prdwise/setup.sh

# If installed per-project
./prdwise/setup.sh
```

The script creates:
- `tasks/` - Task tracking (index.md, next-ids.md, details/, archives/), or the separate folder chosen during setup
- `specs/` - PRDs and specs
- `docs/` - Project documentation
- `docs/tech-stack.md` - Critical: prevents hallucinations. From `defaults/<profile>/tech-stack.md`, else `profiles/<profile>/tech-stack-template.md`
- `CLAUDE.md` - Agent instructions (symlink or copy to `.cursorrules`)

Setup also asks:
- where task files live: `tasks/` in the project (default) or a separate folder by absolute path, written as `tasks_dir=` in `.prdwise` (see `task-management-guide.md` → Tasks Location)
- whether Context7 is installed
- whether to enable learning mode for a new technical or writing project
- which coaching style to use if learning mode is enabled

Each style describes how much of the lifecycle the agent engages in. All leave the typing or writing to you.

Technical coaching styles:
- `strict-coach` - full-lifecycle: Socratic before code, helps during, reviews after
- `guided-practice` - default; skips Socratic phase. Hints, debugging, docs during implementation
- `reviewer-mode` - post-code review only; you implement first, agent reviews

Writing coaching styles:
- `strict-coach` - full-lifecycle: pre-draft Socratic questions, plus review of drafts after
- `editor` - post-draft review only; skip the planning, just review what you bring

Business profile:
- setup does not offer learning mode

Per-task overrides: tasks can override the project default via a `**Learning mode**:` line in the task detail header. Useful for cross-domain tasks. See `docs/enable-learning-mode.md`.

## Zero-Token Management

The `T` CLI manages tasks without using tokens:

```bash
T l        # List active tasks
T d b45    # Show details for task b45
T e b45    # Edit task b45 in your editor
T s b45    # Check current state/progress
```

Add to your shell (setup.sh prompts for this):

```bash
# Bash (~/.bashrc)
export PATH="$PATH:$HOME/.prdwise/scripts"

# Zsh (~/.zshrc)
path+=("$HOME/.prdwise/scripts")

# direnv (project .envrc)
PATH_add ~/.prdwise/scripts
```

## Key Files Reference

| File | Purpose |
|------|---------|
| `agent-task-rules.md` | Terse task rules for agents |
| `create-prd.md` | Product/project planning instructions |
| `create-task.md` | Individual task creation |
| `generate-tasks.md` | Break PRD into tasks |
| `workflows/*.md` | Debugging, analysis, visualization |

See [File Reference](file-reference.md) for complete list.

## Start Working

| What you want | Tell your AI |
|---------------|--------------|
| New project | "New project: Build a CLI tool that..." |
| New feature | "New feature: Add dark mode support" |
| Bug fix | "New task: Fix the login timeout bug" |

Your AI reads the prdwise instructions and guides you through creating specs or tasks.

## Editor Integration
Use setup.sh to create agent file for your particular agentic editor
