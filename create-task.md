# Task Creation Instructions

Create tasks for features, bugs, enhancements. For new projects/major components → `create-prd.md`.

## Process

1. **Receive request**: user describes work.

2. **Clarify** (2-4 questions, reach 95% certainty):
   - Scope boundaries
   - Expected behavior
   - Edge cases
   - Acceptance criteria

   A choice made without asking goes into `**Agent choices**`. When the task comes out of a conversation, only what the user said in it counts as stated; a summary the agent wrote and the user approved with "yes" is not.

3. **Get ID**: read `tasks/next-ids.md`

3b. **Verify available**: `tasks/details/<id>.md` and `tasks/archives/*/<id>.md` must not exist, ID not in `tasks/index.md`. Collision → repeat step 3.

4. **Create files**:

   Check project's agent instructions for `Profile:` line. Use `profiles/<profile>/task-fields.md` for deliverable label and done criteria defaults.

   **Production wiring ownership check:** if the task creates or changes a helper, seam, interface, callback, factory, registry, exported function, step seam, or optional upstream input that production does not call immediately, the task must identify who wires the production call site before the task is accepted. Use one of exactly three outcomes:
   - This task wires production now.
   - Existing task `<id>` wires production later; add this task's ID to `<id>`'s `**Dependencies**` and explain it in `<id>`'s `**Dependency notes**` (never list `<id>` in this task's `**Dependencies**`: that is a cycle); also name it in `**Steps**`, `**Done when**`, or `**Notes**` as applicable.
   - Create and register a new terminal follow-up task now; do not write vague phrases such as "later wiring", "future integration", or "later scheduled work" without a task ID.

   When a task ships a temporary no-op/zero-value stub at the deferred call site, mark it in code with `// WIRING-STUB(owner: <task-id>): <what production should call this>` so the open seam is greppable; a task may not be archived while it owns an unresolved marker (see `agent-task-rules.md`).

   For any non-immediate production wiring, include this block in `tasks/details/<id>.md`:

   ```markdown
   **Production wiring owner**: This task | <task id>

   **Wiring contract**:
   - Producer: [symbol/step/data this task provides]
   - Consumer: [production caller or downstream seam]
   - Production call site: [file/function or named task that owns it]
   - Terminal test: [end-to-end production behavior — exercises the real call path from the production entrypoint — that proves the wire is connected. A test that injects a fake/double at the seam being wired does NOT satisfy this.]
   ```

   a) `tasks/index.md`: `- [ ] <id> brief description`

   b) `tasks/details/<id>.md`:

   ```markdown
   # <id>: Title

   ---

   **Written by**: [model and effort of the writing agent, e.g. `opus-5.5 medium`; effort omitted when unknown; `user` when the user wrote it]

   **Context**: [Why this exists, all background needed]

   **Dependencies**: None | <bare-task-id> [<bare-task-id> ...]

   **Dependency notes**: [Optional — explain each task ID or external prerequisite]
   - `<task-id>`: [Why this task depends on it]
   - External prerequisite: [Reason, if applicable]

   **[Deliverable label from profile]**: Create: [items] | Update: [items]

   **Steps**:
   1. [Action]
   2. [Action]

   **Done when**:
   - [ ] [Criterion]
   - [ ] [Default criteria from profile]

   **Agent choices**: None | [one line each: a choice the writer made that the user did not state — scope edge, edge-case behavior, option picked among several, default — and why]

   **Notes**: [Edge cases, constraints - optional]
   ```

   `**Written by**` is set at creation and never changed; later edits are recorded by whoever makes them. `**Agent choices**` are in force as written, not open questions: they separate what the writer decided from what the user decided (`## Recorded decisions`), so a later problem can be traced to one or the other. A choice the user confirms or changes moves to `## Recorded decisions` and leaves this list.

   When recording a user decision in the task detail, write it under a `## Recorded decisions` heading after the header fields (`**Files**`, `**Steps**`, `**Done when**`, and `**Notes**`) and before the first review section, such as `## Architecture Review`. Put `**Recorded decisions (user, <date>)**` as the block's first line under the heading. Never place this section among the header fields; do not renumber or restructure decisions.

   c) `tasks/next-ids.md`: +5 top-level, +0.5 subtask

5. **Verify**: check the task against every item in `task-checklist.md`, and its claims against the PRD and existing tasks (field names, types, table names, routes). A PRD marked `**Status**: Finished` is history: skip that check and never edit it; the task carries its own context and done-when. A dependency's output this task assumes but that dependency's done-when lacks → add it there or split into a new task. An ambiguous done-when item → add an explicit "Preserved: ..." or "Replaces: ..." constraint. Fix every failure before presenting.

5b. **Architecture review (suggest if applicable)**: if task involves new abstractions, cross-layer coupling, schema changes, or public API contracts → mention to user that `Architect task <id>` is available as a separate step. Do not auto-invoke.

6. **Confirm**: present a one-paragraph summary and the `**Agent choices**` list, not the whole task. Ask the user to confirm, change or reject each choice. Record each answer under `## Recorded decisions` (user, date), remove that choice from `**Agent choices**`, and apply any change to the task. Unanswered choices stay as they are.

## Guidelines

- Set the `**Size**` field (S/M/L) where the profile defines one. See `generate-tasks.md` Step 2.
- Cross-domain task in a learning-mode project: add `**Learning mode**: off` (or `technical` / `writing`) to the task detail header to opt out of or switch the project's default learning-mode behavior for this task. See `[PATH]/profiles/<profile>/task-fields.md`.
