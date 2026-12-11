# prdwise Agent Entry

Read from a project's agent instructions on a trigger phrase or a task operation. Paths here are relative to this file's folder unless they start with `tasks/`, `specs/` or `docs/` (project paths; `tasks/` means the project's Tasks dir).

## Triggers
- "New project:" / "New product:" → `create-prd.md` (questions → PRD → tasks). No implementation.
- "New feature:" / "New task:" → `create-task.md`. Same for features, fixes and enhancements asked for without a trigger.
- "Research task:" / "Architect task:" / "Prep task:" → `research-task.md` / `architect-task.md` / `prep-task.md`
- "Architecture decision:" / "New ADR:" → `create-adr.md`, if the project has `adrs/`. After a task with architectural choices (new technology, significant trade-offs, structural changes), suggest an ADR.
- "Update framework:" / "Sync prdwise:" → `update-framework.md`
- Task lifecycle or state change (create, start, complete, archive, edit state, dependencies, index markers) → `agent-task-rules.md`

## Plan detection
A detailed plan or blueprint, pasted or written in chat, is not a PRD, even if told "implement this". No `specs/prd-*.md` for the scope → `create-prd.md` with the plan as input. Scope covered only by a PRD marked `**Status**: Finished` → `create-task.md`, or `create-prd.md` for major new work. PRD but no tasks in `tasks/index.md` → `generate-tasks.md`. Code only once both exist and the user has reviewed them.

## Writing tasks and PRDs
- Profile fields: `profiles/<profile>/` (PRD sections, task fields)
- Task descriptions understandable without deep framework knowledge.

## Other workflows
- Debugging: `workflows/debugging-workflow.md`
- Data analysis: `workflows/data-analysis-workflow.md`
- Diagrams: `workflows/visualization-workflow.md`
- Articles: `create-article.md`
