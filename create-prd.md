# PRD Creation Instructions

Agent instructions for generating Product Requirement Documents.

A PRD defines **what a product should do** - the complete requirements for a product or major component. Use this for project-level planning, not individual tasks.

---

## When to Use

Create a PRD when:
- Starting a new project (define the whole product)
- Major new component or subsystem
- Significant redesign of existing functionality
- User says "New project:" and describes what they want to build

Use `create-task.md` instead for:
- Individual features in an existing project
- Bug fixes
- Small enhancements
- Tasks already specified in `tasks/details/`

---

## Process

### Step 1: Receive Initial Prompt

User provides brief product/project description.

### Step 2: Ask Clarifying Questions

Ask questions, preferable 3-5, focused on **what** and **why** (not how) until you have 95% certainty that you understand what the user is trying to do.

Format:
```
Before creating the PRD, I need to clarify a few things:

1. [Question about scope/boundaries]
   a) Option A
   b) Option B
   c) Other

2. [Question about user needs]
   a) Option A
   b) Option B

3. [Question about success criteria]
   a) Option A
   b) Option B
```

Focus questions on:
- Problem definition (what problem does this solve?)
- Core functionality (what must it do vs nice-to-have?)
- Scope boundaries (what is explicitly NOT included?)
- Success criteria (how do we know it works?)
- Testing expectations (unit tests? integration? E2E? coverage level?)
- Deployment basics (public-facing? custom domain? how is TLS handled?)

Wait for answers before proceeding.

### Step 3: Generate PRD

Create `specs/prd-<product-name>.md` using the base template below.

**Profile sections**: Check the project's agent instructions for `Profile:` line. If set, read the corresponding `profiles/<profile>/prd-sections.md` and include those sections after the base template sections.

Note: These directories may already exist if user ran `setup.sh`. Only create if missing:
- `tasks/` (with `details/`, `backlog/`, `cancelled/`)
- `specs/`
- `docs/`

### Step 4: Verify Internal Consistency

Before presenting to the user, run three passes against the draft. Fix issues found in each pass before moving on.

**Pass A — Concreteness.** For every described setting, dependency, or data shape, a concrete name/type/structure must exist:
- Every configurable setting has an explicit dotted key name (e.g., `sessions.retention_days`, not "session retention is configurable")
- Every external library/tool/service required by described behavior is named; if undecided, it appears in Open Questions with an owner — not implied
- Every YAML/data structure has field names, types, and which fields are required vs optional
- Every value-shape claim is explicit (string? list? struct?)
- Every requirement involving identifiers, lookup keys, routes, or dispatch mechanisms specifies both the exposed contract (what the caller sees) and the resolution behavior (what actually happens) — flag requirements that name a change without specifying its effect on existing consumers

**Pass B — Edge cases.** For every list, ordering rule, discovery rule, or durability promise:
- Every list/collection specifies duplicate-handling (error? first wins? last wins?)
- Every priority/precedence rule has a tie-break for items not in the list (built-ins, user-defined, alphabetical, etc.)
- Every "we walk/discover/scan" rule states its termination/scope condition and references the relevant boundary setting
- Every "we persist/durable/permanently" claim has failure semantics (lock contention, write failure, fs full — what the user sees, what the session record shows)
- Every parsing/classification rule (flag-vs-positional, identifier-vs-literal, etc.) states its detection rule explicitly, not by example

**Pass C — Cross-section symmetry.** For every configurable setting and every behavioral knob:
- List the setting and every feature that should respect it; walk the PRD and flag any such feature that describes behavior in the setting's domain without referencing the setting
- Same concept named the same way everywhere (no terminology drift)
- Enumerated lists: counts and members match across every section that mentions them
- Resolved items are not still listed as open questions

**Pass D — One mechanism per concern.** Enumerate every shared resource, race, ordering guarantee, or cross-cutting invariant the PRD governs (advisory locks, files written by two or more actors/processes, dedup/idempotency rules, sequencing guarantees). For each, confirm the PRD specifies **exactly one** mechanism that enforces it. When two or more requirements prescribe different mechanisms for the same concern (e.g., a prune-vs-resume race guarded both by a non-blocking lock and by suspending the pruner), reconcile them before finalizing: name one mechanism authoritative and delete or demote the others, or state explicitly how they compose and which is the source of truth. An unreconciled pair is a defect even when each requirement is individually concrete and sensible — it forces the conflict downstream into task decomposition, where the two mechanisms land in different tasks and collide only at implementation. (This differs from Pass C: Pass C checks a named *setting* is honored consistently; Pass D checks an *invariant* is not enforced two different ways.)

### Step 5: Confirm with User

Present PRD summary. Ask if changes needed before task generation.

---

## PRD Template

```markdown
# PRD: [Product Name]

*Requirement numbering: Functional Requirements use gaps of 10 (10, 20, 30...) to leave room for insertions. Write each ID followed by an em dash, never a period (e.g., `10 — The system shall...`), so editors do not render requirements as an ordered list. IDs are stable — insert into a gap (e.g., 25), or use letter suffixes if a gap is full (e.g., 25a, 25b). Never renumber existing IDs.*

## Overview
[2-3 sentences: what this product does and why it matters]

## Goals
[Measurable objectives - what success looks like]
- Goal 1
- Goal 2

## User Stories
[Who uses this and what they need]
- As a [first-time visitor], I want [to see what this product offers] so that [I can decide whether to engage]
- As a [role], I want [capability] so that [benefit]
- As a [role], I want [capability] so that [benefit]

## Functional Requirements
[Explicit, numbered requirements. Assume reader is junior developer. Number in gaps of 10 — see note at top of PRD. Use an em dash after each ID
10 — The system shall...
20 — The system shall...
30 — When [condition], the system shall...

## Non-Goals
[Explicitly out of scope for this work]
- Not included: X
- Not included: Y

## Technical Considerations
[Architecture, integrations, constraints - skip for non-technical projects]
- Must integrate with...
- Constraint: ...

## Success Metrics
[How to measure if product works]
- Metric 1
- Metric 2

[INSERT PROFILE-SPECIFIC SECTIONS HERE - see profiles/<profile>/prd-sections.md]

## Open Questions
[Unresolved items needing input]
- Question 1
- Question 2

## Approval Checklist
- [ ] All requirements are numbered and testable
- [ ] Non-goals clearly exclude common assumptions
- [ ] Entry points defined (root URL, navigation, content discovery, empty states)
- [ ] Open questions won't block task generation
- [ ] Concreteness: every configurable setting has an explicit key name
- [ ] Concreteness: every external library/tool is named (or listed in Open Questions with an owner)
- [ ] Concreteness: every YAML/data shape lists field names, types, and required-vs-optional
- [ ] Edge cases: every list has duplicate-handling and tie-break rules for unlisted items
- [ ] Edge cases: every durability/persistence claim has failure semantics
- [ ] Symmetry: each configurable setting is honored consistently across every feature in its domain
- [ ] One mechanism per concern: no two requirements prescribe competing mechanisms for the same shared resource, race, or invariant
```

---

## After PRD Approval - MANDATORY NEXT STEP

**STOP: Do NOT proceed to implementation.**

After user confirms PRD is complete:
1. Generate tasks using `generate-tasks.md` (includes its own verification step)
2. Get user approval on task list
3. Only then start first task

Implementation without tasks is prohibited. Each piece of work must be tracked in `tasks/index.md`.

---

## Writing Guidelines

- Use explicit, unambiguous language
- Assume reader is a junior developer
- Number Functional Requirements in gaps of 10 (10, 20, 30...) — write IDs with an em dash, not a period (e.g., `10 — The system shall...`); IDs are stable, so insert into gaps or use letter suffixes (e.g., 25a), never renumber
- Avoid jargon without explanation
- Separate "must have" from "nice to have"
- Include concrete examples where helpful
