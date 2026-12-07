# Task Prep Instructions

Run architecture review, then research, on the same task

## Process

1. **Resolve dependencies (pre-flight)**: open `tasks/details/<id>.md`, read its **Dependencies** field. It must be `None` or whitespace-separated bare task IDs; read **Dependency notes** immediately after it for explanations and external prerequisites. Resolve each dependency ID with `ls tasks/details/<depid>.md tasks/archives/*/<depid>.md 2>/dev/null`. Neither path found → STOP and surface to the user before starting the architect pass.

   Classify each resolved dependency as **landed** (resolves under `tasks/archives/*/` — its code is on disk and final) or **pending** (resolves under `tasks/details/` — still an unbuilt or in-progress spec). List the resolved paths and this landed/pending classification so the architect and research passes inherit it.

   - For **landed** deps, the architect and research passes shall check this task's assumptions against the dependency's *as-built* behavior — its actual code and exported symbols, not only its task spec — because a landed dependency may have deviated from its spec during implementation. This re-validation is capability-level, not just symbol-existence: confirm the dependency actually exposes the behavior or API this task consumes (e.g., a suspend/resume control, not merely a package that compiles). A capability the task's spec assumes but the as-built dependency does not provide is a Blocker — surface it for sign-off rather than silently working around it.
   - For **pending** deps, the contract this task is prepped against is *provisional*: it may change when the dependency is built. The architect pass shall record in its audit which dep contracts are provisional, with the recommendation: "re-run prep for this task after <deps> land and before implementing, to re-validate their as-built contracts."

2. **Architect pass**: follow `architect-task.md` against `tasks/details/<id>.md`. Complete its full process (review, classify, edit in place or surface blockers, write audit section).

3. **Gate**:
   - Audit status `blockers surfaced` → STOP. Do not proceed to research. Task scope may change based on user direction; researching now would be wasted.
   - Audit status `sound` or `changes applied` → continue to step 4.

4. **Research pass**: follow `research-task.md` against the same task. The architect pass may have edited Context / Steps / Deliverable — research works against the updated task.

5. **Classify reasoning demand** (technical profile only): if the project's applicable agent-instructions file shows `Profile: technical`, synthesize the architect + research findings into a vendor-neutral tier (`light` | `standard` | `deep`) per the criteria in `reasoning-effort-map.md`, and write `**Reasoning demand**: <tier>` as a header field in `tasks/details/<id>.md` (after the `---` divider, with the other header fields) plus a one-line justification. Other profiles: skip this step. Record only the abstract tier — the tier→model-effort mapping stays in `reasoning-effort-map.md`, so swapping models never touches the task.

6. **Implementation readiness** (technical profile, conditional): use the same applicable project agent-instructions file that established the technical profile (`CLAUDE.md`, `AGENTS.md`, `.cursorrules`, or `.windsurfrules`). Readiness is enabled only when that file both declares `Profile: technical` and contains this exact two-line block, with no intervening nonblank content:

   ```markdown
   ## Technical Prep
   **Implementation readiness packets**: required
   ```

   Missing agent instructions, a non-technical profile, no `## Technical Prep` block, or a setting of `off` disables readiness; never infer `required` from an absent setting. When disabled, skip this step and write no readiness sections. Blank lines may separate the heading and setting because setup emits one, but no other nonblank content may intervene. When enabled, read `technical-prep-readiness.md` from the prdwise framework path referenced by the agent instructions and apply its schema to the current task after research and reasoning-demand classification. Do not copy that policy into the project.

   Write the readiness sections to the task file in both outcomes; the gate labels the packet, it never suppresses it.

   - Gate `proceed` → continue to success output. A `**Shape warning**` is advisory: it does not block, but it must be surfaced in chat.
   - Gate `blocked` → after writing the packet, STOP and print only each readiness blocker and its policy-required recommendation. Do not emit the normal success line or call the task implementation-ready.

   Readiness may propose decomposition but never splits tasks or creates child tasks. Structural reshaping remains a user decision under `architect-task.md`.

7. **Invalidate and rerun prep** when the task changes after prep. A prep result is current only for
   the task scope, dependency contracts, and accepted decisions it examined. Run the complete applicable
   prep workflow again before implementation when any of these occurs:
   - the user resolves, changes, or adds a blocker or readiness exception;
   - the task is split, reshaped, or its files, behaviors, dependencies, or acceptance criteria change;
   - a dependency moves from pending to landed, or its as-built contract differs from the provisional
     contract used during prep; or
   - an ADR or other accepted contract changes an assumption recorded by the task.

   Do not manually change `**Readiness gate**`, `**Recommended implementation effort**`, or packet
   evidence to represent one of these events. Historical notes such as `Resolved` record context but do
   not make the packet current. Replace the existing prep sections in place through the normal workflow,
   using a force or refresh option when the prep tool provides one. Do not implement or schedule a task whose
   readiness packet is known to be stale.

## Output

This section governs chat output and **overrides** any "chat-level summary" guidance in the sub-instruction files (e.g. the chat-summary option in `architect-task.md`'s rules does not apply during prep — routine findings and recommendations live in the task file's `## Architecture Review` section only).

- **Success** (architect status `sound` or `changes applied`, research appended): emit exactly **one line** — the prepped file path, e.g. `Prepped tasks/details/f60.md`. For technical-profile tasks, append the classified tier, e.g. `Prepped tasks/details/f60.md (reasoning demand: standard)`. If required readiness also proceeds, append it after the tier, e.g. `Prepped tasks/details/f60.md (reasoning demand: standard; readiness: proceed)`. Disabled readiness preserves the prior output exactly. Nothing else: no bullet list, no per-section recap, no "no code written / no tests run" notes.
- **Shape warning** (advisory limit exceeded, gate still `proceed`): emit the success line, then one further line naming the observed count and the limit, e.g. `Shape warning: 8 of 6 files — see Proposed Decomposition`. This is the one advisory that breaks the one-line rule, because a warning written only into the task file would never be read in time to act on it.
- **Blockers surfaced**: the only case that prints detail. For architecture blockers, list each blocker with its recommendation before research. For readiness blockers, list only each readiness blocker with its policy-required recommendation after research; emit no success line.

## Rules

- Do not merge or reorder the two passes. Architect first, research second.
- Do not skip the gate. Blockers require user input before research is useful.
- Each sub-instruction file's own rules apply unchanged, except chat output is governed by the `## Output` section above.
- Do not run VCS commands (`hg status`, `hg diff`, `hg log`, etc.) during prep. Prep is read-only research; working-tree state is irrelevant. Codebase exploration in the research pass reads files directly.
