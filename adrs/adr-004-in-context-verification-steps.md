# In-Context Verification Steps for Authoring Workflows

## Status
Accepted

**Source**: 2026-03-05 — In-context verification steps

## Context
Real-world usage (on the PureAwesome project) revealed that agents consistently introduce cross-reference inconsistencies during authoring. Examples: field lists differing between PRD sections, task details drifting from PRD wording ("three blocks" vs "four blocks", "pre-rendered at upload time" vs "server-rendered on request"), resolved decisions left in Open Questions, and missing dependencies. Two external review passes were needed to catch issues the authoring agent itself had introduced moments earlier.

## Decision
Add a verification step to each of the three authoring workflows:

- **`create-prd.md` (Step 4)**: "Verify Internal Consistency" - check from context that enumerated lists match between sections, numeric claims match what's listed, terminology is consistent, and resolved items aren't in Open Questions.
- **`generate-tasks.md` (Step 5)**: "Cross-reference verification" - check from context that tasks are consistent with the PRD and each other: field names, type lists, routes, requirement coverage, dependency validity.
- **`create-task.md` (Step 5)**: "Verify consistency" - check from context that the new task's claims match the PRD and existing tasks.

All steps use the phrase "check from context" rather than "re-read all files." Since the agent just wrote the content, it's already in the context window; re-reading would double token usage without benefit.

## Consequences

### Positive
- Catches inconsistencies at authoring time, before they propagate to implementation
- Zero additional token cost: verification uses context already in memory
- "Check from context" phrasing works across agent platforms (Claude, GPT, Gemini)
- Each workflow owns its verification; no external tool or second agent needed

### Negative
- Effectiveness depends on agent capability; weaker models may not catch subtle inconsistencies
- Adds one step per workflow, slightly increasing authoring time
- If verification proves insufficient, the natural escalation paths (grep-based checks, separate verification agent, detailed checklists) are all more expensive in tokens or complexity
