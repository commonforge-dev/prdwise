# Pre-Implementation Architectural Review Workflow

## Status
Accepted

**Source**: 2026-04-18 — Architect-task workflow

## Context
`research-task.md` covers *how* to implement a task — patterns, files, symbols, schema — but never asks *whether the task is architecturally sound*. Ad-hoc tasks and PRD-broken tasks can slip into implementation with flawed scope, unstated dependencies, or coupling issues that are cheap to catch up front and expensive to unwind later. The framework needs an explicit step that challenges the task itself.

## Decision
Add `architect-task.md` as a standalone pre-implementation workflow, triggered by the phrase "Architect task:" (chosen for symmetry with "Research task:" and distinct from "Architecture decision:" which triggers `create-adr.md`).

The review:
- Assesses the task along five axes (fit with patterns, coupling, contracts, alternatives, ADR candidacy).
- **Edits the task fields in place** when gaps are fixable (under-specified step, missing dependency, ambiguous deliverable).
- **Surfaces blockers to the user** when the task requires reshaping (splits, new prerequisites, conflicts with ADRs or other tasks) — never silently restructures.
- Records a single `## Architecture Review` audit section at the bottom of the task details file; re-runs update it in place.

Deliberately kept separate from `research-task.md`: neither file loads the other's instructions. This preserves token efficiency — routine research runs don't pay the cost of review logic they won't use.

Wired as a light-touch pointer into `create-task.md` and `generate-tasks.md` (mention availability, do not auto-invoke) and as a trigger phrase in `templates/AGENT-INSTRUCTIONS-template.md`.

## Consequences

### Positive
- Catches scope, contract, and coupling issues before implementation when they are cheapest to fix.
- Produces ADR candidates with context already assembled.
- Audit trail inside the task details file for reviewers.
- Zero token cost when not invoked — research runs are unaffected.

### Negative
- One more workflow file to maintain and one more trigger phrase to remember.
- Risk of the review becoming rote if invoked reflexively on every task; guideline is to use it when a task involves new abstractions, cross-layer coupling, schema changes, or public API contracts.
- Review edits can invalidate prior research output, requiring a research rerun.
