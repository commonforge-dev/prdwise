# prdwise CHANGELOG

User-visible features added to the prdwise framework, in reverse chronological order. Used by `update-framework.md` to surface what an existing project may want to adopt.

Entry format: `## YYYY-MM-DD — <title>`. Each entry ends with a `Project-side action:` line describing what an existing project must do to adopt the feature (or `none` if the feature is auto-available).

## 2026-12-11 — Context7 support removed

setup.sh no longer asks about Context7, and the agent template and learning-mode files no longer mention it.

- Project-side action: optional manual edit — delete the `## Documentation Tools` section from the agent instructions file. If `defaults/AGENT-INSTRUCTIONS.md` exists, delete its `[CONTEXT7_BLOCK]` line, or setup copies it into new agent files as is.

## 2026-12-11 — Profile wording in agent instructions

Writing and business agent instructions get Communication, Task First and Tech Stack worded for drafts and deliverables instead of code. Writing: drafting anything to be published needs a task. The template marks profile-specific lines with a `[profile,...] ` prefix that setup.sh keeps or drops.

- Project-side action: manual edit — writing and business projects only: replace the `## Communication`, `### Task First` and `## Tech Stack` bodies with the lines tagged for the project's profile in `templates/AGENT-INSTRUCTIONS-template.md`, without the tag. Technical projects: none.

## 2026-12-11 — Trigger routing moved to agent-entry.md

Trigger-phrase routing, plan detection, task-writing notes and workflow pointers now live in `agent-entry.md`, read only on a trigger or task operation. Agent instructions keep a short pointer block instead of the Task Management, Creating New Work and File References sections, so every turn loads less.

- Project-side action: manual edit — in the agent instructions file, replace the `## Task Management` and `## Creating New Work` sections with the `## prdwise` block from `templates/AGENT-INSTRUCTIONS-template.md` (fill in path, profile, and the ADR line if the project has `adrs/`); delete the `## File References` table; shorten `## Communication` to the template's line for the project's profile; delete the "Verify all mkdir/touch/write commands use relative paths" bullet.

## 2026-12-07 — Initial GitHub release

First release at github.com/commonforge-dev/prdwise. Entries start here; earlier development history is not carried over.

- Project-side action: none
