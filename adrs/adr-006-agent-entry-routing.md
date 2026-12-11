# Trigger Routing in a Shared agent-entry.md

## Status
Accepted

**Source**: 2026-12-11 — Trigger routing moved to agent-entry.md

## Context
Each project's agent instructions carried the full trigger list, plan detection rules, the "without trigger phrase" steps, a File References table of prdwise paths and a long Communication section. That text loads on every turn, even though it is needed only on a trigger or a task operation. Copies also drifted: projects held different subsets of triggers, and adding a workflow meant editing every project's instructions (see ADR-002).

## Decision
Move trigger routing, plan detection, task-writing notes and workflow pointers into `agent-entry.md` at the prdwise root. It is read in place, never copied.

The agent instructions template keeps a short `## prdwise` block: `Profile:`, the `Tasks dir:` line, and one pointer saying when to read `agent-entry.md` (task lifecycle or state change, any trigger phrase, untriggered features or fixes, a detailed plan, debugging, data analysis, diagrams, articles). An optional line adds ADR triggers for projects with `adrs/`. The File References table is dropped; Communication shrinks to one paragraph.

The pointer still names the trigger phrases so the agent recognizes them without reading `agent-entry.md` first. ADR-002's explicit triggers stay; only where they are routed changes.

## Consequences

### Positive
- Fewer always-loaded tokens per turn in every project.
- One routing source: a new workflow or trigger is added to `agent-entry.md` and reaches every project that points to it.
- Project instructions shrink to project-specific rules, so custom rules are easier to see.

### Negative
- One extra file read on a trigger or task operation.
- A new trigger phrase still needs adding to the template pointer, and to existing projects' pointer lines, for the agent to recognize it.
- Projects must use a prdwise path that resolves on the machine; a broken path now loses all routing, not just one workflow.
