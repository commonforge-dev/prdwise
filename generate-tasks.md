# Task Generation Instructions

Break PRDs or feature requests into implementable tasks.

## Process

1. **Analyze source**: read PRD/feature description. Identify core functionality, dependencies, implementation order.

1.5. **Build a requirement inventory.** Before generating any task, enumerate every numbered Functional Requirement in the PRD into a flat list, INCLUDING letter-suffixed sub-requirements (e.g. `25a`, `25b` per the PRD numbering convention in `create-prd.md`). Flag cross-cutting requirements (privacy stance, stderr fallback, error vocabularies, shared formats) separately — these need an explicit owning task even when they read like qualifications inside a parent. The inventory is the input to the Step 6 coverage table.

1.6. **Identify producer/consumer wiring chains.** While building the inventory, flag any requirement that creates a helper, seam, interface, callback, factory, registry, exported function, step seam, or optional upstream input that another production path must call later. For each chain, identify the producer task, consumer task, production call site, and a terminal wiring owner task. If no task owns the production call site, generate a terminal task for that wiring now; do not leave it as implicit "later wiring".

2. **Determine granularity**: each task completable in one session, independently testable, clear acceptance criteria. Split if: multiple unrelated files, backend+frontend, schema+code.

   **Size budget** — a task is over budget when it exceeds *any* of: ~6 deliverable files (`**Files**` Create+Update), ~6 `**Done when**` criteria, or `deep` reasoning demand combined with a large dependency set (~6+ deps). Over-budget tasks take longer than one focused session, produce a large diff that drives more review rounds, and make a review FAIL hard to localize. Split an over-budget task, or — if it is genuinely atomic (e.g. one indivisible contract) — record a one-line justification in its `**Context**` (e.g. "Single task despite 8 files: one indivisible schema-and-migration contract that cannot be split without leaving a broken intermediate state"). Do not leave an over-budget task unsplit and unjustified. Record the estimate in the `**Size**` field where the profile defines one (see `profiles/<profile>/task-fields.md`).

3. **Order by dependencies**: schema → backend/domain → API → frontend → integration → tests

3.5. **Extract test tasks per Testing Requirement block.** When the PRD (or its profile-specific sections — see `profiles/<profile>/`) enumerates testing requirements, generate a dedicated test task per block — do NOT fold these into implementation tasks. Implementation tasks may carry unit-test acceptance criteria, but integration, contract, fuzz, and snapshot tests get their own task per PRD block. Profiles vary in test-category prefix (`t*`, etc.) — use whatever the project's `next-ids.md` defines.

4. **Create task files** (per `agent-task-rules.md`):
   - Read `tasks/next-ids.md` for ID
   - Add to `tasks/index.md`
   - Create `tasks/details/<id>.md`
   - Update `tasks/next-ids.md`

5. **Cross-reference verification**: check every task is consistent with PRD and other tasks. Look for: claims drifting from PRD wording (field names, types, table names, routes), requirements with no corresponding task, dependencies referencing nonexistent tasks, tasks contradicting each other. Dependency interface gaps: task B assumes something from task A not in A's done-when criteria (e.g., B says "use owner_username field from API" but A never commits to that field). Bidirectional check — also flag the inverse: when a requirement owned by task B mandates a behavior on a component another task A owns (e.g., a requirement owned by B says "the cache must invalidate on logout", where the cache is task A's deliverable), task A's **Done when** must explicitly commit to that capability. A requirement is not "covered" merely because its owning task cites it; if it imposes a capability on another task's deliverable, that capability must appear as an explicit Done-when criterion in the providing task. Flag a missing provider commitment as a coverage gap. Tasks changing identifiers/routes/keys/selectors → both contract and resolution must be explicit. Validate dependency IDs against `tasks/index.md` and `tasks/archives/` (archived = valid). Fix issues before proceeding.

   **Production wiring gaps:** for each producer/consumer chain from Step 1.6, verify that one task explicitly owns the production call site and names an end-to-end terminal test proving the connection. A helper/seam task is not complete coverage by itself. If a task says "when present", "optional upstream input", "later wiring", "future integration", "follow-up wiring", or "production stub", it is `AMBIGUOUS` unless the wording names an existing or newly generated terminal owner task. Fix by either adding the production call site to the current task or generating the terminal owner task immediately.

   **Dependency-cycle check (no cycles allowed).** Build the `**Dependencies**` graph across all generated and existing tasks and confirm it is acyclic. A cycle — direct (A depends on B, B depends on A) or transitive (A→B→C→A) — means the work cannot be ordered and is a decomposition error. Do **not** resolve a cycle by merging the tasks into one larger task (that just hides the cycle inside an over-budget task — see the Step 2 size budget). Instead re-decompose along a clean seam: extract the shared contract/interface the cycle turns on into its own small task that both sides depend on, so the dependency only ever points one way. Treat any remaining cycle as a blocker and surface it to the user before presenting the task list.

   **Dependency-field validation:** `**Dependencies**:` is exactly `None` or whitespace-separated bare task IDs. Put explanations and external prerequisites only in the immediately following optional `**Dependency notes**:` block. Any step or `**Done when**` criterion that relies on another task or its output requires that task's bare ID in `**Dependencies**:`; verify the consumed output appears in the providing task's `**Done when**`.

6. **Present summary with coverage table**: produce a printed PRD-req → task(s) mapping covering every requirement from the Step 1.5 inventory, flagging any requirement with no owning task as `MISSING` and any sub-requirement covered only implicitly inside a parent's acceptance text as `AMBIGUOUS`. The table is the primary artifact of this step — no requirement should be unaccounted for. Include production wiring ownership for any Step 1.6 chain, and flag any helper/seam without a terminal production owner as `MISSING` or `AMBIGUOUS`.

   Coverage table columns must include wiring ownership when applicable:

   ```markdown
   | Req | Task(s) | Producer | Consumer | Terminal wiring owner | Status |
   |-----|---------|----------|----------|------------------------|--------|
   | 30 (OAuth login) | b65/b70/t25 | b65 | b70 | t25 | covered |
   ```

   Also confirm no dependency bottlenecks. For any task involving significant architectural decisions (new abstractions, cross-layer coupling, schema changes, public API contracts), note that `Architect task <id>` is available as a separate pre-implementation step. Present for user approval.

7. **STOP** — do not implement. User selects task, agent follows `agent-task-rules.md`.

## Task Template

```markdown
# <id>: Title

**Context**: [Why this task exists, background for implementation]

**PRD reqs**: [explicit list of every numbered + lettered Functional Requirement this task covers, e.g. `20, 30, 30a, 40` — use "None" for tasks that do not derive from a PRD (ad-hoc bug fix, dependency bump)]

**Dependencies**: None | <bare-task-id> [<bare-task-id> ...]

**Dependency notes**: [Optional — explain each task ID or external prerequisite]
- `<task-id>`: [Why this task depends on it]
- External prerequisite: [Reason, if applicable]

**Production wiring owner**: [omit if this task has no deferred production call-site wiring | This task | <task id>]

**Wiring contract**: [omit if not applicable]
- Producer: [symbol/step/data this task provides]
- Consumer: [production caller or downstream seam]
- Production call site: [file/function or named task that owns it]
- Terminal test: [end-to-end production behavior — exercises the real call path from the production entrypoint — that proves the wire is connected. A test that injects a fake/double at the seam being wired does NOT satisfy this.]

**Files**: Create: [paths] | Update: [paths]

**Steps**:
1. [Specific action]
2. [Specific action]

**Done when**:
- [ ] [Criterion]
- [ ] Tests pass
```

`**PRD reqs**` is constant across profiles — every task that derives from a PRD names its requirements. It is not a profile-specific field like the deliverable label.

## Subtasks

Parent: v100 → Subtasks: v100.0, v100.5 — step from the subtask value on the `Increment:` line in `tasks/next-ids.md` (example assumes `+0.5 subtask`)

## Example

Feature: User auth with OAuth

```
[ ] d50  users table migration
[ ] d55  oauth_tokens table migration
[ ] b60  user repository
[ ] b65  OAuth service (Google)
[ ] b70  auth handlers
[ ] b75  auth middleware
[ ] f80  login page
[ ] f85  auth state store
[ ] f90  protected routes
[ ] t25  auth integration tests
```

Prefixes: d=database, b=backend, f=frontend, t=testing

Each task's detail file under `tasks/details/` carries the `**PRD reqs**` field naming the Functional Requirements it covers (e.g. `b65` might cite the OAuth-service requirements from the PRD's Functional Requirements section). Tests are split out as their own task (`t25`) per Step 3.5 rather than folded into the backend or frontend tasks.

## Category Labels

Group tasks under plain, descriptive headers. No jargon.

Good: "Database Setup", "API Endpoints", "User Interface", "Tests", "Shared Components"
Bad: "Cross-Cutting Concerns", "Infrastructure Layer", "Domain Logic", "Persistence"

Category name requires architecture knowledge to understand → simplify it.

## Guidelines

- Self-contained: include all context for implementation
- Extract relevant PRD content INTO task — never require reading PRD later
- Small enough to complete without context loss
- Always include "Tests pass" in acceptance criteria
- Flag blocking dependencies explicitly in `**Dependency notes**`; the `**Dependencies**:` line contains only `None` or whitespace-separated bare task IDs.
- A step or `**Done when**` criterion that relies on another task or its output requires that task's bare ID in `**Dependencies**:`; explain why in `**Dependency notes**:`.
- **Copy literal lists.** When a PRD requirement enumerates items in a fixed order (display rows, error categories, supported values, event kinds, allowlisted commands, status fields, route names), copy the list verbatim into `**Steps**` and `**Done when**`. Do not summarize to "all items from req N" — the list IS the requirement.
- **Pin event/emission payloads.** When a PRD requirement specifies an event, log line, response body, or other structured emission with a defined shape, enumerate the payload fields by name and type in `**Done when**`. "Emits X" alone is insufficient.
- **List parallel siblings explicitly.** When a single PRD requirement names N implementations or N targets ("ship adapters for A **and** B", "support providers X, Y, Z", "validate against schemas P and Q"), the task's `**Done when**` must list each by name. Implicit "implements the listed items" is insufficient.
- **No implicit-only coverage.** A task scoping multiple PRD sub-requirements must cite each by ID in both `**PRD reqs**` and `**Done when**`. A sub-requirement covered only implicitly inside a parent's acceptance text does not count as covered. The Step 6 coverage table flags any sub-requirement that lacks an explicit citation as `AMBIGUOUS`.
- **Verify durable effects at their store.** When a requirement says state is written, flushed, or persisted (a file, an event record, a DB row), the `**Done when**` must require a test that reads the artifact back from its real store. An in-memory assertion alone does not satisfy a "written"/"flushed" contract.
- **Cover boundary bypasses.** When a requirement gates execution or refuses input (permissions, validators, shell/argument/command parsing), the `**Done when**` must require an adversarial negative test table (bypass via prefixes, quoting, encoding, normalization) that all resolve to deny. Happy-path acceptance does not satisfy a "refuses X" contract.
- **No implied production wiring.** If a task creates a helper/seam that production does not call immediately, name the production wiring owner and terminal test. Vague references to later integration do not count as coverage.
- **Re-verify coverage at board close.** The Step 6 coverage table is authored at generation time; before a PRD or milestone is declared complete, re-run it against current file truth plus the reachability gate (see `standards.md`). "All tasks archived" is not "feature reachable" — a requirement whose function exists but is unreachable from the entrypoint is not covered, even when its task is closed.
