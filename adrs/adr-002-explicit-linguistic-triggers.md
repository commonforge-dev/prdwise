# Explicit Linguistic Triggers for Workflow Dispatch

## Status
Accepted

**Source**: 2026-01-20 — Explicit "New project:" and "New feature:" triggers

## Context
Agents needed a reliable way to determine which workflow to follow when a user starts new work. Implicit intent detection (trying to infer from natural language whether a request is a "new project" vs. a "new feature") is unreliable across different agent platforms and leads to agents choosing the wrong workflow or skipping the specification phase entirely.

## Decision
Use explicit trigger phrases in the agent instructions template for deterministic workflow dispatch:
- "New project:" or "New product:" triggers the full PRD workflow (`create-prd.md`)
- "New feature:" or "New task:" triggers individual task creation (`create-task.md`)
- Requests without trigger phrases fall back to the standard task creation flow

These triggers are documented in `templates/AGENT-INSTRUCTIONS-template.md` and copied into each project's agent instructions during setup. The `setup.sh` script was also updated to provide better context before the `next-ids.md` review step, explaining category prefixes with concrete examples.

## Consequences

### Positive
- Deterministic dispatch: same phrase produces same workflow regardless of agent platform
- Users learn a small vocabulary (two trigger patterns) that works everywhere
- Fallback behavior (no trigger -> task creation) handles the common case without friction

### Negative
- Users must remember to use trigger phrases for correct routing; forgetting means defaulting to task creation even when a PRD was needed
- The trigger phrase list is fixed in the template; adding new workflows requires updating the template and all existing project agent instructions
