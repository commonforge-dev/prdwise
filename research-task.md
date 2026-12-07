# Task Research Instructions

Research implementation requirements for a task. Record findings in its details file. Do NOT write implementation code.

## Process

1. **Read task**: open `tasks/details/<id>.md`, understand context, dependencies and dependency notes, steps, acceptance criteria.

2. **Read dependencies**: read the bare task IDs in `**Dependencies**` and their `**Dependency notes**`; then read their details files. Resolve each ID with `ls tasks/details/<id>.md tasks/archives/*/<id>.md 2>/dev/null`. Understand what they produce that this task consumes.

3. **Explore codebase** — same exploration as if implementing now:
   - Existing code this task modifies or extends
   - Patterns to follow (e.g., "list transfers follows same pattern as ListItems in internal/handlers/items.go")
   - Shared types, utilities, helpers to reuse
   - Relevant schema/migrations
   - Route registration, middleware as applicable
   - `docs/tech-stack.md` if task involves tooling decisions

4. **Append `## Research` section** to `tasks/details/<id>.md`:

   **Patterns to follow**
   Existing code as template. Format: description → `symbolName` in `relative/path/file.ext`

   **Files to modify**
   Relative paths of existing files needing changes, with brief note on what changes.

   **Files to create**
   Relative paths of new files, with brief note on purpose.

   **Key symbols**
   Functions, types, structs, interfaces, routes to use/modify. Format: `symbolName` in `relative/path/file.ext` — what it does / why it matters.

   **Schema changes**
   DB migrations, new tables, altered columns. "None" if N/A.

   **Notes**
   Edge cases, non-obvious decisions, discoveries implementer should know. "None" if nothing notable.

## Rules

- Never use line numbers (they shift)
- Relative paths for all project file references
- Reference symbols by name + file path
- Research only — no implementation code
- Only modify task details file
- Concise: names and paths, not code dumps
- Task description wrong/incomplete → note discrepancy in Notes
