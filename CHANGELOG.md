# prdwise CHANGELOG

User-visible features added to the prdwise framework, in reverse chronological order. Used by `update-framework.md` to surface what an existing project may want to adopt.

Entry format: `## YYYY-MM-DD — <title>`. Each entry ends with a `Project-side action:` line describing what an existing project must do to adopt the feature (or `none` if the feature is auto-available).

## 2026-12-11 — Wiring owner links point from owner to wired task

When a task adds a seam that production does not call yet, the owner task (an existing task or a new terminal task) now lists the wiring task's ID in its own `**Dependencies**` and explains it in `**Dependency notes**`. The wiring task no longer lists its owner in its own `**Dependencies**`, because that direction makes a cycle when the owner depends on the task it wires. `task-checklist.md` C4 is updated to match. Task details written under the old direction will fail C3/C4 review until the link is moved.

- Modified: create-task.md (production wiring ownership check), task-checklist.md (C4)
- Project-side action: Open task details that list a wiring owner ID in their own `**Dependencies**` must move that link to the owner's `**Dependencies**`.

## 2026-12-11 — Finished PRDs become history

Once the user confirms a PRD complete, `generate-tasks.md` adds `**Status**: Finished — YYYY-MM-DD` under its title. New tasks are not checked against a Finished PRD and never edit it; work in its scope goes through `create-task.md`.

- Project-side action: manual edit — technical-profile projects: in `### Task First`, replace "The pipeline is always: PRD on filesystem → tasks on filesystem → user reviews both → implement." with the `[technical]` sentence from `templates/AGENT-INSTRUCTIONS-template.md`. Projects with a local finished-PRD rule: delete it. For each PRD whose tasks are all done, ask the user whether to mark it Finished.

## 2026-12-11 — Task checklist, Written by and Agent choices fields

`task-checklist.md` holds the numbered checks (`C1`–`C13`) a task detail must meet; `create-task.md` and `generate-tasks.md` check against it, and task reviews can cite its IDs. New task details carry `**Written by**` (model and effort of the writer) and `**Agent choices**` (choices the writer made that the user did not state). The confirm step shows the user the agent choices; answers move to `## Recorded decisions`. Together they let a task problem be traced to the writer or to the request, and task quality be compared by model.

- Project-side action: none for new tasks. Optional: a task-review prompt can cite `task-checklist.md` IDs, and treat `**Agent choices**` as reviewable, unlike `## Recorded decisions`.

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
