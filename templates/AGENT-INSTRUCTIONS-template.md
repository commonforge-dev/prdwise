## Task Management

Read `[PATH]/agent-task-rules.md` BEFORE a task lifecycle or state-changing operation: create, start, complete, archive, or edit task state, dependencies, or index markers. Not for read-only lookups.

Profile: `[PROFILE]` — see `[PATH]/profiles/[PROFILE]/` for PRD sections and task fields

Tasks dir: `tasks_dir=` value in `.prdwise` at the project root, else `tasks/` — every `tasks/` path in prdwise files means this folder

[LEARNING_MODE_BLOCK]

[CONTEXT7_BLOCK]

[TECHNICAL_PREP_BLOCK]

## Session Start
1. If tasks exist: search `tasks/index.md` for `[i]` in-progress lines (e.g. grep); do not read the whole file
2. If resuming: read first 10 lines of `tasks/details/<id>.md` for state
3. If no active tasks: ask user what to work on

## Creating New Work

Trigger phrase → read and follow the matching doc in `[PATH]/`:
- "New project:" / "New product:" → `create-prd.md`. No implementation.
- "New feature:" / "New task:" → `create-task.md`. Same for untriggered features, fixes, enhancements.
- "Research task:" / "Architect task:" / "Prep task:" → `research-task.md` / `architect-task.md` / `prep-task.md`
- "Architecture decision:" / "New ADR:" → `create-adr.md`. Suggest one after tasks with architectural choices. [ADR]
- "Update framework:" / "Sync prdwise:" → `update-framework.md`

**Plan detection**: a detailed plan or blueprint, pasted or written in chat, is not a PRD, even if told "implement this". No `specs/prd-*.md` for the scope → `create-prd.md` with the plan as input. PRD but no tasks in `tasks/index.md` → `generate-tasks.md`. Code only once both exist.

## Communication

Use plain language accessible to developers of all experience levels:
- Avoid jargon, architecture terms, and academic concepts without explanation
- Prefer concrete names over abstract patterns (e.g., "Shared Components" not "Cross-Cutting Concerns")
- When technical terms are necessary, briefly explain them
- Task descriptions should be understandable without deep framework knowledge

## Guardrails

### Task First
Before writing implementation code: confirm an active task exists in `tasks/index.md`. Tasks must be created following the prdwise framework (`[PATH]/generate-tasks.md` or `[PATH]/create-task.md`) with detail files in `tasks/details/`. Tasks created ad-hoc by the agent outside this framework do not count. The pipeline is always: PRD on filesystem → tasks on filesystem → user reviews both → implement.

### File Paths
- Use relative paths for all project files (e.g., `src/`, `internal/`, not `/home/user/...`)
- Exception: `~/prdwise/` or `~/.prdwise/` allowed for framework references
- Never write files outside current working directory
- Verify all mkdir/touch/write commands use relative paths (no leading `/`)
- Exception: the configured Tasks dir, which may be an absolute path outside the project; other files stay restricted

## Tech Stack

Read `docs/tech-stack.md` before:
- Creating a task, or changing its Files or steps
- Suggesting installation commands (npm/pnpm, pip/uv, etc.)
- Recommending tools, libraries, or frameworks
- Any implementation that touches build/tooling

[COMMENT_STYLE_BLOCK]

## Project-Specific Rules

[CUSTOMIZE: Add project-specific rules below]

## File References

| Purpose | Location |
|---------|----------|
| Tech stack (tooling/standards) | `docs/tech-stack.md` |
| Task management rules | `[PATH]/agent-task-rules.md` |
| PRD creation (projects) | `[PATH]/create-prd.md` |
| Task creation (features) | `[PATH]/create-task.md` |
| Task generation from PRD | `[PATH]/generate-tasks.md` |
| Article creation | `[PATH]/create-article.md` |
| Debugging methodology | `[PATH]/workflows/debugging-workflow.md` |
| Data analysis methodology | `[PATH]/workflows/data-analysis-workflow.md` |
| Diagram generation | `[PATH]/workflows/visualization-workflow.md` |
| Active tasks | `tasks/index.md` |
| Task details (with state header) | `tasks/details/<id>.md` |
| Feature specs | `specs/prd-*.md` |
| Task research | `[PATH]/research-task.md` |
| Task architecture review | `[PATH]/architect-task.md` |
| Task prep (architect + research) | `[PATH]/prep-task.md` |
| Framework update sync | `[PATH]/update-framework.md` |
| Archived tasks | `tasks/archives/YYYYMM/<id>.md` |
| ADR creation | `[PATH]/create-adr.md` | [ADR]
