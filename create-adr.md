# ADR Creation Instructions

Create ADRs for architectural decisions, technology choices, significant trade-offs. NOT for bug fixes, routine tasks, or housekeeping.

## Timing

- Write after the change ships and holds. An ADR written before the code exists is a prediction and gets superseded. Never block a task waiting for one.
- Write first only when being wrong is expensive or cannot be undone: external or legal constraint, persisted on-disk format needing migration, security/authorization boundary.
- One decision, one file: a reversal amends the original under a dated `## Revision` heading, not a new ADR.

## Process

1. **Receive request**: User describes an architectural decision.

2. **Clarify** (2-3 questions, reach 95% certainty):
   - What alternatives were considered?
   - What constraints drove this decision?
   - What are the expected trade-offs?

3. **Get number**: Scan `adrs/` for highest NNN in `adr-NNN-*.md`, increment by 1. Start at 001 if empty.

4. **Create file**: `adrs/adr-NNN-kebab-case-title.md` using `templates/adr-template.md` format:
   - Status: Accepted
   - Context: capture the problem and drivers — self-contained, no external references
   - Decision: specific choice made, not the problem
   - Consequences: concrete positives and negatives

5. **Verify specificity**: Decision section names the exact choice. Consequences are measurable, not vague.

6. **Confirm**: Present summary, ask if changes needed.

## Guidelines

- One decision per ADR
- Title captures the decision, not the problem (e.g., "Use SQLite for local storage" not "Database selection")
- Self-contained: include all context inline
- Keep context focused on drivers, not background narrative

## Writing style

Write for a developer new to the project. Rules:
- Open Context with a concrete case: two inputs that look alike, and what each actually does.
- Plain words. Name a term the first time it appears ("grant: a saved permission").
- Short sentences, one idea per paragraph. Each numbered decision starts with a bold one-line rule.
- Name functions and files only where an implementer needs them, never as the explanation.
- In Context, list what ruled out the simpler fixes, one line each.
- Consequences say what a user notices ("asks again once"), not internal mechanics.
- A `## Revision` added to an older ADR follows these rules; leave the older text as it is.
