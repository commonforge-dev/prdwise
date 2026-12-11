# Agent Task Management Rules

## Directory Structure

- `tasks/index.md` - Active tasks: [ ] pending, [i] in-progress, [x] done
- `tasks/next-ids.md` - ID allocation — READ BEFORE CREATING TASKS
- `tasks/details/<id>.md` - Task spec (context, steps, done-when checklist)
- `tasks/backlog/` - index.md + <blid>.md files
- `tasks/archives/YYYYMM/` - Archived tasks: <id>.md files
- `tasks/cancelled/` - Cancelled backlog items

## Session Start

1. Read `tasks/index.md` for task list and markers
2. Resuming: `grep "^Next:\|^Blocked:" tasks/details/<id>.md` for context
3. Starting fresh: ask user which task to work on

**Before implementing**: confirm active task in `index.md`. No matching task → create one first or ask user. Never code without a task.

## Session End

Update header in `tasks/details/<id>.md`:
- Set `Next:` to specific next action
- Add `Blocked:` if blocked
- Work done → update index.md marker

## Checking Task Status

Quick: index.md markers — `[ ]` pending, `[i]` in-progress, `[x]` done.

Full context: read first 10 lines of details file for:
- Next: current action (if in-progress)
- Blocked: blocker (if any)
- Outcome: deviations from spec (if completed)

Incomplete state → verify work evidence: check if files in "Files:" field exist/changed.

Completed tasks: also check "Done when" items marked `[x]`.

## Creating Task

1. Read `tasks/next-ids.md` for exact next ID and the `Increment:` line
2. Verify ID available: `tasks/details/<id>.md` and `tasks/archives/*/<id>.md` must not exist, `<id>` not in `tasks/index.md`. Collision → re-read `next-ids.md`, repeat.
3. Tooling/deps/install → read `docs/tech-stack.md`
4. Add to `tasks/index.md`: `- [ ] <id> brief description`
5. Create `tasks/details/<id>.md`:
   ```
   # <id>: Title

   ---

   **Context**: ...
   **Dependencies**: None | <bare-task-id> [<bare-task-id> ...]
   **Dependency notes**: ... (optional; immediately after Dependencies)
   **Files**: ...
   **Steps**: ...
   **Done when**: ...
   ```
6. Update `tasks/next-ids.md` by the amounts on its `Increment:` line — never a hardcoded step
7. Verify: `**Dependencies**:` is `None` or whitespace-separated bare task IDs only; `**Dependency notes**:` immediately follows when explanations or external prerequisites apply. A step or **Done when** criterion referencing another task or its output → that task's bare ID must appear in **Dependencies**

**Verify all three files modified before proceeding.**

## Starting Task

**Before writing implementation code**, complete both steps:

1. **Resolve dependencies**: each bare ID in **Dependencies** → check `tasks/index.md` first, then `tasks/archives/*/<id>.md` (archives are nested under `YYYYMM/`, so a bare `tasks/archives/<id>.md` will miss them). Satisfied if `[x]` in index.md OR the glob resolves to a file. Only flag missing if absent from both. Read **Dependency notes** for explanations and external prerequisites; external prerequisites are not dependency IDs.
2. Add `Next:` line with first action to `tasks/details/<id>.md`
3. Change `[ ]` to `[i]` in `tasks/index.md`

`[ ]` in index.md = NOT started. No implementation code for pending tasks.

## Per-task Learning Mode Override

If the project has a `## Learning Mode` block in the agent file, check the task detail header for a `**Learning mode**:` line before applying learning-mode rules:

- `off` → skip learning mode for this task; use normal mode
- `writing` → follow `learn-writing.md` rules for this task
- `technical` → follow `learn-technical.md` rules for this task
- absent → use the project default

The override applies only to the single task. Other tasks in the same session use the project default unless they carry their own override.

## Implementation Effort

Technical tasks prepped via `prep-task.md` carry a `**Reasoning demand**:` header line (`light` | `standard` | `deep`), and tasks prepped with readiness packets also carry `**Recommended implementation effort**`. At task start, set effort by the precedence rule in the `## Use` section of `reasoning-effort-map.md` (prdwise framework dir, alongside this file). Neither line present → your normal default.

## During Task

Mark progress as you go. After completing a step or verifiable unit → immediately mark corresponding "Done when" item `[x]` in `tasks/details/<id>.md`. Do not batch check-offs at completion.

## Self-Review (before completing)

**Mandatory before declaring any task done.** Re-read `tasks/details/<id>.md` and audit every file created or modified.

1. **Spec compliance**: re-read task spec top to bottom. Each requirement → find exact line of code satisfying it. No specific line → not done.
2. **API contract**: check every response body, status code, error path against spec. Spec defines response shape → match exactly, flag missing/extra fields. Spec silent on shape → note it, don't change code, raise with user.
3. **Security/authorization**: each endpoint → trace auth path. Who can reach this code, should they? Check leaked credentials, hardcoded secrets, exposed internal IDs.
4. **Test coverage**: each "Done when" item → confirm test exists that would fail if behavior broke. Multiple input methods mentioned → each needs a test.
5. **Wiring closure**: if the task carries a `**Production wiring owner**` block — when it names `This task`, confirm the Terminal test drives the real production entrypoint (no fake/double substituted at the seam being wired) and is green; when it names another task, confirm that task exists and is still open. A task that ships or leaves a no-op/zero-value stub for a seam it owns is **not done**; any deliberately deferred stub must carry a `// WIRING-STUB(owner: <task-id>): …` marker naming an open owner.
6. **After any fix**: re-run entire checklist. Issues cluster.

## Completing Task

Requires user approval.

1. Complete self-review — do not skip
2. Verify all "Done when" items are `[x]`
3. Spec deviations → note for review
4. **Ask user to verify completion**
5. After approval, update `tasks/details/<id>.md`:
   - Remove `Next:` and `Blocked:` lines
   - Add `Outcome:` if deviations exist
6. Update `tasks/index.md`: `[i]` → `[x]`
7. **Verify both files updated**
8. Do NOT condense or move files yet
9. **Ask user about archiving** (see below)

## Archiving Task

**Ask user before archiving** — never archive automatically. Archive location: `tasks/archives/YYYYMM/`.

**Wiring precondition**: do not archive a task that still ships a no-op/zero-value stub for a seam it owns, or whose `**Production wiring owner**` names a task that is missing or already closed without wiring. Resolve (wire) any `// WIRING-STUB(owner: <id>)` marker this task owns, or re-point it to a still-open task, first.

Archive the details file as-is — do not condense by default.

1. Create `tasks/archives/YYYYMM/` if missing
2. Move `tasks/details/<id>.md` via VCS-aware command (`git mv`, `hg mv`); fall back to `mv` if untracked
3. Remove line from `tasks/index.md`

**Optional — condense** (only when the user explicitly asks): condense the archived file **in place** (edit, not create new):
   - Keep: title, 1-3 sentence summary, files touched, key decisions, date
   - Remove: code examples, step-by-step instructions, specs
   - Target: 15-50 lines

## Backlog

**Create:** get ID from `next-ids.md` → create `tasks/backlog/<blid>.md` → add to `tasks/backlog/index.md` → update `next-ids.md`

**Promote:** get active ID → update ID in file → move to `tasks/details/<id>.md` → add to `tasks/index.md` → remove from `tasks/backlog/index.md` → update `next-ids.md`

**Cancel:** move to `tasks/cancelled/<blid>.md` → remove from `tasks/backlog/index.md`

## Task IDs

Categories: defined in `tasks/next-ids.md` (project-specific).

Increments: defined by the `Increment:` line in `tasks/next-ids.md` (format: `Increment: +N top-level, +M subtask`). Read it before allocating any ID; apply the top-level value to a new task ID and the subtask value to subtask IDs. Line missing or unparseable → use `+5 top-level, +0.5 subtask` and tell the user the line is absent. Never assume a step from existing IDs.

Backlog prefix: `bl` — backlog IDs use the same `Increment:` values.

## Critical Rules

**TASK FIRST**: user asks for implementation → STOP. Check `tasks/index.md` for matching task. No match → create task or clarify. Never implement without active task.

**NO AUTONOMOUS TASK CREATION**: never create tasks from discovered work (reviews, audits, debugging, code reading). Found issues → report to user as findings. User decides: fold into current task, create new tasks, or ignore.

**Single Source of State**: state lives only in index.md markers (`[ ]`/`[i]`/`[x]`). Never add State line to details files. Details hold context (Next, Blocked, Outcome, Done-when), not state.

**Task Management**: never create directly in `tasks/archives/`. Always read `next-ids.md` first. Always update all three files. Archive only named task, never batch.

**Workflow**: never skip PRD to implementation — generate tasks first. All work tracked before starting.

**Paths**: relative paths from project root (`src/main.go`, not `/home/.../src/main.go`). Exceptions: the prdwise framework dir for framework refs; the configured Tasks dir, which may be absolute and outside cwd. Never create other files outside cwd. Verify no leading `/` before file operations.

**Tech Stack**: read `docs/tech-stack.md` before suggesting package managers, install commands, or tool choices.

**Session Hygiene**: update index marker before ending any session where work was done.
