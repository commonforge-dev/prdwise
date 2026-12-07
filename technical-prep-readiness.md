# Technical Prep Readiness

Framework-root instruction read by path and never copied into a project. Apply only after architecture review and research for a technical project whose agent instructions require implementation-readiness packets.

## Output Shape

Write these sections into the current task detail. Optional sections appear only when applicable.

```markdown
## Implementation Readiness

**Readiness gate**: proceed | blocked
**Decision basis**: [one concise evidence-based sentence]
**Blockers**: None | [numbered material decisions or shape-gate failures]
**Shape warning**: [omit unless an advisory limit was exceeded]
**Readiness exception**: None | approved

## Implementation Packet

**Recommended implementation effort**: m | h | x
**Effort rationale**: [evidence-based rationale]
**Verification profile**: docs-only | targeted | full

### Changed Scope
- Production files: [relative paths; None if none]
- Configuration files: [relative paths; None if none]
- Test files: [relative paths; None if none]
- Documentation files: [relative paths; None if none]

### Semantic Reference Sweep
| Trigger | Search terms | Evidence | Result |
|---------|--------------|----------|--------|

### Review Preflight
- Dependencies and as-built/provisional contracts: ...
- Contracts and invariants: ...
- Failure paths: ...
- Compatibility or rollout risks: ...
- Review lenses: ...

### Test Matrix
| Behavior | Check type | Level/entrypoint | Assertion or observable artifact | Boundary/negative coverage |
|----------|------------|------------------|---------------------------------|----------------------------|

### Manual Verification
| Action or command | Environment/fixtures | Expected observation |
|-------------------|----------------------|----------------------|

### Proposed Decomposition
[Required only for Size L + Reasoning demand deep; otherwise omit]
```

Use relative project paths throughout. Name symbols as `symbol in relative/path`. Do not emit empty optional sections.

## Evidence Rules

### Changed Scope and Review Preflight

`Changed Scope` must name every production, configuration, test, and documentation file expected to change; use `None` only after checking that category. Paths must be distinct relative paths, not directories or globs.

The review preflight is an evidence record, not a generic checklist. In its five rows, record:

- every landed dependency and its verified as-built contract, and every pending dependency and its provisional contract;
- caller-visible contracts and all correctness, ownership, and lifecycle invariants;
- expected failure paths and their handling;
- compatibility, deployment, migration, and rollout risks;
- task-specific review lenses, such as security, concurrency, persistence, migration, public API, or generated output.

The review preflight must name every changed production, configuration, and test file in its applicable evidence rows; `Changed Scope` records the same complete path set by category. `None` is valid only after examining the category and finding no applicable evidence or risk.

### Semantic Reference Sweep

Run a sweep when the task changes or consumes any of these categories: route or command, configuration key, schema or migration, persisted format, exported API, authorization boundary, event, lifecycle hook, or generated artifact. Add one row per triggered category. Non-triggered categories need no row.

Each row records the exact search terms used and either relevant evidence as `symbol in relative/path` or an explicit zero-result statement. Retain at most the three most relevant references per trigger and twelve references total. If either limit omits results, state why the retained references sufficiently represent callers, definitions, and affected behavior.

### Test Matrix

List every independently falsifiable behavior exactly once, with one automated check, manual check, or explicit justified exclusion. A behavior is independently falsifiable only when a distinct assertion or manual observation could prove it incorrect.

Each row must name the behavior, check type, test level and production entrypoint, assertion or observable artifact, and applicable negative or boundary coverage. For an exclusion, put the justification in the assertion/artifact cell and still identify the affected production entrypoint. Do not combine behaviors that need distinct assertions or observations.

### Verification Profile and Manual Verification

Select the narrowest profile whose selection criteria hold:

- `docs-only`: no production or configuration file changes. Verify rendered or consumed documentation, links, and examples; manual actions may inspect or invoke the consuming tool.
- `targeted`: any production or configuration file changes. Exercise every changed entrypoint and observe its durable or visible result.
- `full`: the change touches a critical flow, deployment, migration, compatibility, or rollback surface. Perform targeted verification plus those flows and checks.

"Exercise an entrypoint" means driving the changed code the way something real drives it, not necessarily through a user-facing surface. When the changed code has no human-invocable entrypoint, the action is whatever consumes it: an example program or test binary that calls the changed API, or the tool that reads the changed configuration key. Record that invocation and its observable result. A repo with no UI or CLI still gets a real `targeted` pass.

`Manual Verification` must list reproducible actions or commands, required environment and fixtures, and expected observations. Include every manual check selected by the test matrix and every action required by the chosen profile; do not leave this table empty.

### Implementation Effort

Use `reasoning-effort-map.md` as the effort rubric, and its `## Use` section for how this field relates to `Reasoning demand`. The packet supplies the evidence for the recommendation:

- Recommend `m` only for local mechanical work with established patterns and focused regression checks.
- Recommend `h` by default for a concrete packet with named invariants and independent review and tests.
- Recommend `x` only when the packet identifies an unresolved material decision or non-local invariant, explains why its declared review and tests cannot reliably falsify an incorrect `h` implementation, and states a downgrade condition: clarified contract, added production-path test, split, or completed design decision.

Put this evidence and any downgrade condition in `Effort rationale`. An unresolved material implementation decision also blocks readiness under the gate below; an `x` recommendation never bypasses that gate.

## Readiness Gate

Write both sections to the task detail in every case, including a blocked one. `blocked` labels a complete packet; it never suppresses one.

Two independent gates apply. Evaluate both only after the packet is complete.

### Correctness Gate

Set `**Readiness gate**: blocked` when an unresolved material implementation decision changes a public contract, data shape, compatibility guarantee, security boundary, ownership or lifecycle rule, or correctness invariant and lacks a recorded user decision. This gate is not configurable, and no exception or limits setting overrides it.

A pending declared dependency is not a blocker and never sets the gate on its own. For each one, record the dependency and the provisional contract it supplies in `**Decision basis**` or on a line beside it inside `## Implementation Readiness`; name it and that contract again in the `### Review Preflight` dependency row; and, inside `## Implementation Readiness`, recommend "once <ids> land, run `prep-open-tasks.sh --only <this task's own id> --force` to validate their as-built contracts". Write that command literally, with this task's own id after `--only` — a refresh aimed at a dependency leaves this task unrefreshed — never phrased as running prep with the force option left out, and never as an action to take before the dependency lands.

Queue ordering already keeps a dependent task from starting before its dependency lands; gating readiness on it as well would stop the task and require a manual clearance for a condition the queue resolves on its own. A packet that omits any of the records above is refused, so the information survives without the stop.

## Shape Gate

Read `**Readiness limits**` from the same agent-instructions block that enabled packets:

```markdown
**Readiness limits**: <files> files, <behaviors> behaviors, <mode>
```

`<files>` and `<behaviors>` are positive integers. `<mode>` is `advisory` or `blocking`; an omitted mode means `advisory`. The whole line may instead read `**Readiness limits**: none`, which disables this gate entirely. A missing, malformed, or unparseable line or value falls back to `6 files, 6 behaviors, advisory` for the affected part, and any breach text names that fallback so the reader knows which line to add.

A project may write `production files` in place of `files` to leave test files uncounted:

```markdown
**Readiness limits**: <files> production files, <behaviors> behaviors, <mode>
```

Both spellings are valid and neither is malformed; `<files> files` remains the default. Prefer the narrower one where a changed production file reliably drags a mirroring test file along, so counting both spends the budget twice on one unit of work — a project measuring its own packets can check this by asking how many counted test paths share a directory and stem with a production path already counted. Keep the default where test files are authored, reviewed, or land independently of the production files they cover, or where test paths are the main thing a reviewer must hold in mind.

A mode word may instead follow a single dimension, which then governs only that dimension:

```markdown
**Readiness limits**: <files> production files blocking, <behaviors> behaviors advisory
```

A dimension with its own mode uses it; a dimension without one uses the trailing mode. The trailing mode may be omitted only when every dimension carries its own. A dimension written without a mode is followed by a comma, which is what keeps `6 files, 6 behaviors, advisory` reading exactly as it always has. All three spellings are valid and none is malformed; the single trailing mode remains the default.

Use a per-dimension mode where a project has measured that one dimension predicts its review cost and another does not, so the predictive one can block while the other only warns. Keep the single trailing mode where both dimensions carry the same weight, or where the project has not measured.

Count against the limits:

- Files: distinct paths across `Production files` and `Configuration files`, plus `Test files` unless the limits line says `production files`. Documentation files never count under either spelling.
- Behaviors: test-matrix rows representing independently falsifiable behaviors.

On a breach, state the observed count, the limit in the limits line's own wording (`files` or `production files`), whether the limit came from the project line or the framework fallback, and the mode that dimension resolved to. Then, for each breached dimension:

- resolved mode `advisory` — leave the gate where it was, write `**Shape warning**` with that breach text, and include `### Proposed Decomposition`. Advisory never blocks and never suppresses the packet.
- resolved mode `blocking` — set `**Readiness gate**: blocked` unless the task carries a matching prior exception.

Two dimensions can breach in the same run with different modes. The packet then carries both a `**Shape warning**` and `**Readiness gate**: blocked`; the advisory outcome never clears the blocking one.

Only when the breached dimension's mode is `blocking` may a prior recorded user exception in the task detail override a file or behavior limit. An exception is neither required nor honored for a dimension whose mode is `advisory`. It must have exactly this complete record:

```markdown
## Readiness Exception
**Approved by**: [user name or "user"]
**Approved on**: YYYY-MM-DD
**Exceeded limit**: files | behaviors
**Scope**: [what this exception covers]
**Reason**: [why it remains one task]
```

`**Exceeded limit**` names the dimension, always `files` or `behaviors`; it stays `files` under either spelling of the limits line. Honor it only when every field is present and its exceeded limit and scope match the current breach. Do not infer, create, or backfill an exception. It cannot override a material implementation decision. Set the packet's `**Readiness exception**: approved` only when honoring it; otherwise use `None`.

For a blocked packet, number every blocker in `Blockers` and attach a concrete recommendation to clarify the decision, record a user exception, or ask the user to reshape or decompose the work. Do not split work or create child tasks.

When a shape-gate breach is the blocker, print the exception record above as a fillable block with the date and `Exceeded limit` already filled in, so the user can paste it into the task without opening this policy. Never print it for a correctness-gate blocker: an exception cannot clear one.

## Large Deep Tasks

When the task header contains both `**Size**: L` and `**Reasoning demand**: deep`, include `### Proposed Decomposition`. Name independently deliverable seams, their order and dependencies, and the atomic portion that would remain in the current task. This is only a proposal for user decision: it does not alter the task, override architecture review, split work, or create child tasks.
