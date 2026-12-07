# Task-First Guardrail and Commit Verification

## Status
Accepted

**Source**: 2026-01-20 — Task First guardrail

## Context
Agents frequently started writing implementation code without first creating or selecting a task in `tasks/index.md`. This led to untracked work: code changes with no associated task, no acceptance criteria, and no audit trail. The existing "never implement without active task" rule in the Workflow section of `agent-task-rules.md` was too buried to be effective.

## Decision
Add a prominent "TASK FIRST" guardrail at two levels:

1. **In `agent-task-rules.md`**: A bold-formatted rule in Critical Rules stating that any implementation request must first be matched to a task in `tasks/index.md`. If no match exists, the agent must create a task or ask the user which task the work belongs to. A second placement in Session Start reinforces the check before any work begins.

2. **In `templates/AGENT-INSTRUCTIONS-template.md`**: A new "Task First" guardrail section so every project's agent instructions carry the rule.

The previously redundant phrasing in the Workflow rule ("Never implement without active task in `index.md`") was removed since the new TASK FIRST rule covers it more forcefully.

## Consequences

### Positive
- All implementation work is tracked via tasks before code is written
- The rule appears early (Session Start) and prominently (Critical Rules), making it hard for agents to miss
- Projects bootstrapped from the template inherit the guardrail automatically

### Negative
- Adds friction for trivial one-line fixes that don't warrant a full task
- Agents that don't read the full instruction file may still miss the rule, though dual placement reduces this risk
