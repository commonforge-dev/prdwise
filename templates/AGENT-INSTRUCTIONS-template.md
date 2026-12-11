## prdwise

Profile: `[PROFILE]`
Tasks dir: `tasks_dir=` value in `.prdwise` at the project root, else `tasks/` — every `tasks/` path in prdwise files means this folder

Read `[PATH]/agent-entry.md` before: a task lifecycle or state change (create, start, complete, archive, edit state, dependencies, index markers; not read-only lookups); a trigger phrase ("New project:", "New product:", "New feature:", "New task:", "Research task:", "Architect task:", "Prep task:", "Update framework:", "Sync prdwise:"); a feature, fix or enhancement asked for without a trigger; a detailed implementation plan from the user; debugging, data analysis, diagrams, or article planning.
Also before "Architecture decision:" or "New ADR:", and after a task with architectural choices. [ADR]

[LEARNING_MODE_BLOCK]

[TECHNICAL_PREP_BLOCK]

## Session Start
1. If tasks exist: search `tasks/index.md` for `[i]` in-progress lines (e.g. grep); do not read the whole file
2. If resuming: read first 10 lines of `tasks/details/<id>.md` for state
3. If no active tasks: ask user what to work on

## Communication

[technical] Plain language for developers of all experience levels: explain jargon and architecture terms when they are needed; concrete names over abstract patterns ("Shared Components", not "Cross-Cutting Concerns").
[writing,business] Plain language for readers of all experience levels: explain jargon when it is needed; concrete names over abstract terms.

## Guardrails

### Task First
[technical] Before writing implementation code: confirm an active task exists in `tasks/index.md`. Tasks must be created following the prdwise framework (`[PATH]/generate-tasks.md` or `[PATH]/create-task.md`) with detail files in `tasks/details/`. Tasks created ad-hoc by the agent outside this framework do not count. New project: PRD on filesystem → tasks on filesystem → user reviews both → implement. After its PRD is marked `**Status**: Finished`: task on filesystem → user reviews it → implement.
[writing] Before drafting anything to be published (article, post, chapter, newsletter): confirm an active task exists in `tasks/index.md`, created via `[PATH]/create-task.md` or `[PATH]/generate-tasks.md` with a detail file in `tasks/details/`; for an article the task file is its plan. Ad-hoc tasks created by the agent do not count. Quick edits and notes need no task.
[business] Before producing a deliverable (document, campaign, outreach, anything published or sent): confirm an active task exists in `tasks/index.md`, created via `[PATH]/create-task.md` or `[PATH]/generate-tasks.md` with a detail file in `tasks/details/`. Ad-hoc tasks created by the agent do not count. Discussion, analysis and recording decisions need no task. Larger work: PRD → tasks → user reviews both → produce.

### File Paths
- Use relative paths for all project files (e.g., `src/`, `internal/`, not `/home/user/...`)
- Exception: `[PATH]/` allowed for framework references
- Never write files outside current working directory
- Exception: the configured Tasks dir, which may be an absolute path outside the project; other files stay restricted

## Tech Stack

[technical] Read `docs/tech-stack.md` before:
[technical] - Creating a task, or changing its Files or steps
[technical] - Suggesting installation commands (npm/pnpm, pip/uv, etc.)
[technical] - Recommending tools, libraries, or frameworks
[technical] - Any implementation that touches build/tooling
[writing] Read `docs/tech-stack.md` before: creating a task or changing its Deliverables; choosing a publishing platform, format, citation style or tool.
[business] Read `docs/tech-stack.md` before: creating a task or changing its Deliverables or steps; recommending tools, services or vendors; work that touches where files live or which services the business runs.

[COMMENT_STYLE_BLOCK]

## Project-Specific Rules

[CUSTOMIZE: Add project-specific rules below]
