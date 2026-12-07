# Task Creation Instructions

Create tasks for features, bugs, enhancements. For new projects/major components → `create-prd.md`.

## Process

1. **Receive request**: user describes work.

2. **Clarify** (2-4 questions, reach 95% certainty):
   - Scope boundaries
   - Expected behavior
   - Edge cases
   - Acceptance criteria

3. **Get ID**: read `tasks/next-ids.md`

3b. **Verify available**: `tasks/details/<id>.md` and `tasks/archives/*/<id>.md` must not exist, ID not in `tasks/index.md`. Collision → repeat step 3.

4. **Create files**:

   Check project's agent instructions for `Profile:` line. Use `profiles/<profile>/task-fields.md` for deliverable label and done criteria defaults.

   **Production wiring ownership check:** if the task creates or changes a helper, seam, interface, callback, factory, registry, exported function, step seam, or optional upstream input that production does not call immediately, the task must identify who wires the production call site before the task is accepted. Use one of exactly three outcomes:
   - This task wires production now.
   - Existing task `<id>` wires production later; list that bare ID in `**Dependencies**` and explain it in `**Dependency notes**`; also name it in `**Steps**`, `**Done when**`, or `**Notes**` as applicable.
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

   **Notes**: [Edge cases, constraints - optional]
   ```

   When recording a user decision in the task detail, write it under a `## Recorded decisions` heading after the header fields (`**Files**`, `**Steps**`, `**Done when**`, and `**Notes**`) and before the first review section, such as `## Architecture Review`. Put `**Recorded decisions (user, <date>)**` as the block's first line under the heading. Never place this section among the header fields; do not renumber or restructure decisions.

   c) `tasks/next-ids.md`: +5 top-level, +0.5 subtask

5. **Verify consistency**: check new task's claims match PRD and existing tasks — field names, types, table names, routes, dependencies must align. `**Dependencies**:` is exactly `None` or whitespace-separated bare task IDs; put explanations and external prerequisites only in the immediately following optional `**Dependency notes**:` block. Any step or done-when criterion that relies on another task or its output → that task's bare ID must appear in `**Dependencies**:`. For each dependency, verify reverse: if this task assumes specific output from dependency (API field, endpoint, DB column, UI component), that output must appear in dependency's done-when. Missing → add to dependency or split into new task. Validate dependency IDs against `tasks/index.md` and `tasks/archives/` (archived = valid). Task changing identifiers/routes/config keys/selectors → specify both exposed contract and resolution behavior across affected layers. Each done-when criterion must not be satisfiable under conflicting interpretations; ambiguous → add explicit "Preserved: ..." or "Replaces: ..." constraint. Fix issues before presenting.

   **Wiring-gap verification:** scan the task text for phrases such as "when present", "optional upstream input", "later wiring", "future integration", "follow-up wiring", or "production stub". If any phrase describes a production call-site gap, verify the task has a `**Production wiring owner**` block and that the named owner task exists (or is created in this same operation). If no owner exists, the task is incomplete; either wire production in this task or create the terminal owner task before presenting.

5b. **Architecture review (suggest if applicable)**: if task involves new abstractions, cross-layer coupling, schema changes, or public API contracts → mention to user that `Architect task <id>` is available as a separate step. Do not auto-invoke.

6. **Confirm**: present summary, ask if changes needed.

## Guidelines

- Self-contained: include all context, never require reading other files
- Context captures "why" not just "what"
- Specific acceptance criteria
- Verify durable effects at their store: when a criterion says state is written, flushed, or persisted (a file, an event record, a DB row), require a test that reads the artifact back from its real store — an in-memory assertion alone does not satisfy a "written"/"flushed" contract
- Cover boundary bypasses: when a criterion gates execution or refuses input (permissions, validators, shell/argument/command parsing), require an adversarial negative test table of bypass attempts (prefixes, quoting, encoding, normalization) that all resolve to deny — happy-path acceptance does not satisfy a "refuses X" contract
- Completability: every `**Done when**` criterion is achievable given only the listed `**Dependencies**`. A criterion or step that relies on another task or its output requires that task's bare ID in `**Dependencies**:`; explain why in `**Dependency notes**:`. Trace assumptions: step says "use X from dependency's API/schema/output" → verify X in dependency's done-when.
- Size budget: a task over ~6 deliverable files, ~6 "Done when" criteria, or `deep` reasoning demand with ~6+ dependencies is over budget — it runs past one focused session and produces a large, hard-to-review diff. Split it, or record a one-line justification in `**Context**` if it is genuinely atomic. Set the `**Size**` field (S/M/L) where the profile defines one. See `generate-tasks.md` Step 2.
- No dependency cycles: a new task must not create a `**Dependencies**` cycle (direct or transitive) with existing tasks. If the work seems to need a mutual dependency, extract the shared contract into its own small task both sides depend on rather than pointing the deps both ways.
- Modifying behavior → state what changes AND what must remain unchanged
- List all files touched
- Cross-domain task in a learning-mode project: add `**Learning mode**: off` (or `technical` / `writing`) to the task detail header to opt out of or switch the project's default learning-mode behavior for this task. See `[PATH]/profiles/<profile>/task-fields.md`.
