# Task Architecture Review Instructions

Review whether a task is architecturally sound before implementation. Distinct from `create-adr.md` (records a decision) and from `research-task.md` (gathers implementation detail) — do not load either.

## Process

1. **Read task**: open `tasks/details/<id>.md`, understand context, dependencies and dependency notes, deliverable, steps, done-when, notes.

2. **Read dependencies**: read the bare task IDs in `**Dependencies**` and their `**Dependency notes**`; resolve each ID with `ls tasks/details/<id>.md tasks/archives/*/<id>.md 2>/dev/null`. Understand what each produces that this task consumes. While doing so, **check for a dependency cycle**: does any dependency (directly or transitively, through its own `**Dependencies**`) depend back on this task? A cycle cannot be ordered and is a decomposition error — record it as a Blocker (step 4), and recommend extracting the shared contract into its own small task both sides depend on, rather than merging the cycle into one larger task.

3. **Assess along six axes** (skip axes with no findings):
   - **Fit with existing patterns** — aligns with or diverges from codebase patterns and prior tasks.
   - **Boundary & coupling** — module boundaries, cross-layer deps, leaked internals.
   - **Data model & contracts** — schema changes, new public APIs/routes/types, downstream assumptions.
   - **Concurrency & safety** — for any requirement involving locks, shared files, atomic writes, or two or more processes/goroutines that may touch the same resource, trace two concurrent actors through the specified sequence and confirm no lost update, race, or broken mutual exclusion (ordering of create/lock/write/rename steps; what a partial failure leaves behind). A race or unsafe ordering in the *requirement itself* is a finding even when the task faithfully matches the PRD. If the safe fix would change a locking, file-ownership, or atomicity contract, flag it as an ADR candidate — and as a Blocker when it contradicts a dependency or another task's contract.
   - **Alternatives considered** — one or two realistic alternatives, why the current approach wins.
   - **ADR candidate** — does this warrant a formal ADR? Suggest only; do not create.

4. **Classify findings and act**:
   - **Sound** (no material concerns): append the audit entry with status `sound`. Stop.
   - **Fixable within the task** (under-specified step, missing dependency link, ambiguous deliverable, wrong field value): **edit the task fields in place** (Context / Dependencies / Dependency notes / Deliverable / Steps / Done when / Notes). Keep `**Dependencies**:` machine-safe: `None` or whitespace-separated bare task IDs only; place reasons and external prerequisites in the immediately following optional `**Dependency notes**:` block. Record each change + reason in the audit entry.
   - **Requires reshaping** (split into multiple tasks, missing prerequisite task not yet created, contradicts an existing ADR, schema conflict with another task): do NOT silently rewrite. Record findings under `Blockers`, surface to the user, wait for direction before editing or splitting.

   During a blocker-resolution pass, record each resulting user decision in the task detail under a `## Recorded decisions` heading after the header fields (`**Files**`, `**Steps**`, `**Done when**`, and `**Notes**`) and before `## Architecture Review`. Put `**Recorded decisions (user, <date>)**` as the block's first line under the heading. Keep the existing `## Architecture Review` update-in-place instruction unchanged; this placement rule governs only where the user decisions are written.

5. **Suggest ADR if applicable**: if review surfaces a decision worth formalizing, point to `create-adr.md`. Do not create the ADR here.

6. **Write or update the audit section** at the bottom of `tasks/details/<id>.md`:

   ```
   ## Architecture Review

   **Reviewed YYYY-MM-DD**: [sound | changes applied | blockers surfaced]

   Changes applied:
   - [what changed in which field, and why]

   Risks:
   - [finding] — Recommendation: [concrete action: edit step N to X / add follow-up task / accept because Y]

   Blockers (require user decision):
   - [finding] — Recommendation: [suggested reshape / split / prerequisite task]

   ADR candidate: [title, or "None"]
   ```

   Omit subsections that don't apply. On re-run, **update the existing section in place** — single dated block, not accumulated entries.

## Rules

- Never use line numbers (they shift).
- Relative paths. Symbol references as `` `name` in `relative/path` ``.
- Corrections go in task fields, not in the audit section. Audit is metadata only.
- Edit in place for fixable gaps; surface blockers for structural reshaping — never silently restructure.
- Every risk, finding, or blocker surfaced — in the audit section **or** in the chat-level summary — must include a concrete recommendation (fix-in-place edit, follow-up task, ADR suggestion, or explicit "accept and proceed, because …"). A finding without a recommendation is incomplete output.
- Suggest ADRs, don't create them. Point to `create-adr.md`.
- Single audit section per task; update it on re-run, don't accumulate stale dated entries.
- No implementation code.
- Use today's date from the `date` command — never make up dates.
- If task edits invalidate prior `## Research` output (changed scope, new files, changed contracts), note in audit that research should be rerun.
