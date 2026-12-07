# Task Management Guide

A human-readable guide to the task management system for agentic development.

## Why This System?

Agentic code editors (Claude Code, Cursor, Windsurf, etc.) work best with:

1. **Clear task boundaries** - Agents lose context in long sessions. Small, well-defined tasks prevent drift.

2. **Session resumption** - Agents start fresh each session. Per-task state files tell them where to pick up.

3. **Minimal context loading** - Agents have limited context windows. Split index from details so they load only what's needed.

4. **Explicit IDs** - Referencing "task v95" is cheaper than describing the task repeatedly.

## System Overview

```
tasks/
├── index.md          # What exists (quick scan)
├── state-<id>.md     # Per-task state (created when task starts, deleted when done)
├── next-ids.md       # What's next (prevent collisions)
├── details/          # Full specs (load on demand)
├── backlog/          # Future work (separate from active)
├── archives/YYYYMM/  # History (out of active context)
└── cancelled/        # Rejected ideas (preserved for reference)
```

### Why This Structure?

| File | Problem Solved |
|------|----------------|
| `index.md` | Agent can see all tasks without loading details |
| `state-<id>.md` | Per-task state enables concurrent sessions without conflicts |
| `next-ids.md` | No ID collisions across sessions |
| `details/` | Full context loaded only when working on task |
| `backlog/` | "Someday" doesn't clutter "now" |
| `archives/YYYYMM/` | Completed work archived, searchable, not in active context |

## Setup

### 1. Create Directory Structure

```bash
mkdir -p tasks/details tasks/backlog tasks/cancelled tasks/archives
```

### 2. Initialize Index Files

**tasks/index.md:**
```markdown
# Active Tasks

## Frontend

## Backend

## Infrastructure
```

**tasks/state-<id>.md** (created when starting a task):
```markdown
# Task State: <id>

## Task
<id> - <title from index>

## Last Action

## Next Step

## Blockers

## Decisions Made
```

State files are created per-task and deleted when the task completes. This allows multiple sessions to work on different tasks concurrently without conflicts.

**tasks/next-ids.md:**
```markdown
# Next Available IDs

## Active Tasks
| Category | Next ID |
|----------|---------|
| v | v5 |
| g | g5 |
| i | i5 |
| t | t5 |
| d | d5 |
| m | m5 |

## Backlog Tasks
| Category | Next ID |
|----------|---------|
| blv | blv5 |
| blg | blg5 |
| bli | bli5 |
```

**tasks/backlog/index.md:**
```markdown
# Backlog

Ideas and future work not yet scheduled.
```

### 3. Add Agent Instructions

Copy `templates/AGENT-INSTRUCTIONS.md` to your project root as `CLAUDE.md` or `AGENTS.md`:

```bash
# Global installation
cp ~/.prdwise/templates/AGENT-INSTRUCTIONS.md ./CLAUDE.md

# Per-project installation
cp prdwise/templates/AGENT-INSTRUCTIONS.md ./CLAUDE.md
```

Symlink the agent rules for automatic updates:

```bash
# Global installation
ln -s ~/.prdwise/agent-task-rules.md ./docs/agent-task-rules.md

# Per-project installation
ln -s prdwise/agent-task-rules.md ./docs/agent-task-rules.md
```

Edit the instructions file to replace `[PATH]` with your prdwise location and customize project-specific rules.

## Workflow

### Starting a Feature

1. **Small feature**: Create task directly in `tasks/details/`
2. **Large feature**: Create PRD first (`specs/prd-*.md`), then generate tasks

### Daily Work

1. Open editor, agent lists `tasks/state-*.md` to find active tasks
2. Agent resumes from state file or asks which task to work on
3. Work proceeds with task spec from `tasks/details/<id>.md`
4. Before closing, agent updates `tasks/state-<id>.md`

### Completing Work

1. Mark task `[x]` in index when done
2. Archive when ready (move details to `YYYYMM/` unchanged)
3. Optionally condense the archived details file — an explicit extra step, not part of archiving

## Task ID Categories

Customize for your project. The goal is quick identification:

| Prefix | Typical Use |
|--------|-------------|
| f | Frontend |
| b | Backend |
| i | Infrastructure |
| t | Testing |
| d | Database |
| m | Documentation |
| s | Static/marketing |

**Examples by stack:**
- Python/Django: `f` (frontend), `b` (backend), `d` (database)
- React/Node: `r` (React), `n` (Node), `d` (database)
- Go/Vue: `v` (Vue), `g` (Go), `d` (database)

Backlog tasks prefix with `bl`: `blf5`, `blb10`, etc.

### Why +5 Increments?

Leaves room for inserting related tasks:
- v95, v100, v105 are planned
- v97 can be inserted if v95 needs a follow-up

Subtasks use +0.5: v100.0, v100.5, v101.0

Both values are the defaults, not fixed rules — they live on the `Increment:` line in `tasks/next-ids.md`, and agents step by whatever that line says. Want wider spacing? Edit the line to `Increment: +10 top-level, +1 subtask`.

## Tips

### Keep Tasks Small

If a task description exceeds 100 lines, split it. Agents work better with focused scope.

### Update State Before Ending

The state file is only useful if current. Make updating `tasks/state-<id>.md` part of your end-of-session routine.

### Archive Promptly

Completed tasks in `index.md` add noise. Archive after verification to keep the active list clean.

### Use Backlog Generously

Ideas that aren't actionable now belong in backlog, not active tasks. Promote when ready.

## Tasks Location

Setup asks where task files live and writes the answer as `tasks_dir=<value>` in `.prdwise` at the project root. The `Tasks dir:` line under `Profile:` in the agent instructions file points agents to it. Every `tasks/` path in prdwise files means that folder: with `tasks_dir=/work/project-tasks`, `tasks/details/v5.md` is `/work/project-tasks/details/v5.md`. No `.prdwise` or no key means `tasks/`. Scripts get the absolute folder from `T dir`, run from the project root; it exits non-zero with empty stdout when the folder is missing.

| Choice | Pros | Cons |
|--------|------|------|
| `tasks/` inside the project (default) | Anyone who gets the project gets its tasks; nothing to configure | Every task change (status, new task, edit, archive) is also a change to the project and mixes with the project's own changes |
| Separate folder (absolute path) | Task changes never touch the project, when the folder is outside it | Anyone else working on the project needs both folders and must set the path to their copy; the path is tied to one machine; the project alone no longer shows planned or done work |

Why it works this way:
- **Archives under the tasks folder** in every layout: archiving would otherwise still change the project, and one layout needs one rule.
- **Restricted path characters** (`tasks/` or an absolute path of letters, digits, `.`, `_`, `-`, `/`): scripts and agents resolve it with no escaping or quoting.
- **`.prdwise` is the only source**, with no environment variable: one plain `key=value` file that bash, other languages, and agents read the same way. It is separate from the agent instructions, so an absolute path, which is machine-specific, can differ per copy of the project without editing shared instructions.
Run `T` and agents from the project root; `tasks/` is resolved from there.

## VCS Notes

This system is VCS-agnostic. Works with:
- Git
- Mercurial
- No VCS (just files)

The `tasks/` directory can be:
- Committed (shared with team)
- Ignored (personal workflow)
- Partially committed (index yes, details optional)
