# Technical Task Fields

## Deliverable Label
Files

## Task Detail Template
```markdown
**Dependencies**: None | <bare-task-id> [<bare-task-id> ...]

**Dependency notes**: optional
- `<task-id>`: reason this task depends on it.
- External prerequisite: reason, when applicable.

**Files**: Create: [paths] | Update: [paths]
```

## Done Criteria Defaults
- Tests pass
- Code reviewed (if team project)
- No new unreachable functions — the reachability gate is clean (for a project that wires one; see `standards.md`)

## Optional Fields

- `**Learning mode**: off | writing | technical` — overrides the project's default learning-mode behavior for this task only. Use `off` for tasks that should ignore learning mode, or `writing` for occasional writing work in a technical project (e.g., release notes). Omit when the project default is correct.
- `**Reasoning demand**: light | standard | deep` — vendor-neutral tier recording the task's intrinsic difficulty. Normally written by `prep-task.md`, not by hand. `reasoning-effort-map.md` (`## Use`) defines how it becomes an implementation effort setting and how it relates to the packet's effort recommendation.
- `## Implementation Readiness` and `## Implementation Packet` — prep-generated sections for technical projects whose agent instructions require packets. They record the proceed/blocked gate and the scoped evidence defined by `technical-prep-readiness.md`; omit when packets are off.
- `## Readiness Exception` — hand-written by the user, only needed when the breached dimension's `**Readiness limits**` mode is `blocking` and a task legitimately exceeds that limit. Add it before re-running prep; prep never creates or infers one, and it cannot excuse an unresolved design decision. All five fields are required:
  ```markdown
  ## Readiness Exception
  **Approved by**: [user name or "user"]
  **Approved on**: YYYY-MM-DD
  **Exceeded limit**: files | behaviors
  **Scope**: [what this exception covers]
  **Reason**: [why it remains one task]
  ```
- `## Recorded decisions` — answers the user gave to a question the task raised: a `Blockers (require user decision):` item, an audit `Decision:` bullet, or a scope choice settled in conversation. Place it after the header fields (`**Files**`, `**Steps**`, `**Done when**`, `**Notes**`) and before the first review section, so a reader meets the settled answers before the reasoning that produced them. Open the block with `**Recorded decisions (user, YYYY-MM-DD)**`, or `**Recorded decisions (inherited from <task-id>, user, YYYY-MM-DD)**` when the decisions were made on another task and this one adopts them — the source ID says whose blocker the answer settled, which a bare label loses. Either way the date is the date the user decided, not the date it was copied. A later session appends a new dated entry to the existing block rather than starting a second section, and never renumbers or rewrites earlier entries. The date is load-bearing beyond presentation: a review dated before a recorded decision is out of date, so an undated entry cannot resolve a blocker. Prep does not write this section and must not reorder it. A confirmed or changed `**Agent choices**` entry moves here as a user decision.

- `**Size**: S | M | L` — coarse scope estimate from the `generate-tasks.md` Step 2 size budget. `S` = a few files, one focused session; `M` = the typical prepped task; `L` = at/over the budget (~6+ files, ~6+ `Done when`, or `deep` + many deps) and must carry a one-line split-or-justify note in `**Context**`. An `L` task is a flag to reconsider splitting, not a license to skip the budget. Omit only for trivial ad-hoc fixes.
