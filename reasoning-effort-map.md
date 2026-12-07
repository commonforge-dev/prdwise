# Reasoning Effort Map

Maps a task's vendor-neutral **Reasoning demand** (`light` | `standard` | `deep`) and implementation packet to an implementation effort setting: `m`, `h`, or `x`. Demand is recorded during prep (see `prep-task.md`, technical profile only). Runner adapters may translate these settings to a model-specific control; task files never name models.

Demand describes the task's *intrinsic risk*, independent of prep quality or runner. Prep lowers discovery cost and can make correctness independently falsifiable; it does not erase the risk signal.

## Tiers

- **light** — boilerplate: renames, doc edits, a single file cloning an existing template, thin I/O wrappers, registry/dispatch glue.
- **standard** — default for prepped implementation work: contract-following against a researched task.
- **deep** — any of: custom serialization/parsing (sum types, discriminated unions, codecs); concurrency / ordering / locking; security-sensitive correctness (canonicalization, path-scope containment, permission matching — a near-miss is a vulnerability); cross-cutting invariants spanning files/records; subtle merge/dedup/diff algorithms.

The criteria describe the work, not any model, so they are portable. This tier list is the single source of truth — other files reference it rather than restating it.

## Implementation Effort

- `m` — local, mechanical work with established patterns and focused regression checks.
- `h` — default for a concrete, well-prepped implementation packet with named invariants and independent review/tests. This includes most permission, root-boundary, persistence, concurrency, parser, and cross-record work.
- `x` — only when the implementer must resolve a material design ambiguity, derive a correctness rule, or reason through interacting invariants that the declared independent tests and review cannot reliably falsify.

Do not infer implementation effort directly from reasoning demand. `deep` requires a stronger review preflight and adversarial tests, not automatic `x`. A concrete packet with independent coverage normally runs at `h`, even for deep work.

Every `x` recommendation must state:

1. The unresolved decision or non-local invariant.
2. Why the specified independent tests and review lenses cannot reliably catch an incorrect `h` implementation.
3. The downgrade condition: a clarified contract, added production-path test, split, or completed design decision.

## Use

Two task fields can carry an effort signal, and they bind at different times. This section is the only place that relationship is defined; other files cite it instead of restating it.

- `**Recommended implementation effort**` — written into the readiness packet at prep time by `technical-prep-readiness.md`. Early-bound: the evidence justifying it (named invariants, declared independent coverage, absence of unresolved decisions) exists only in the packet and is not re-derivable later from a tier.
- `**Reasoning demand**` — written by `prep-task.md` as an intrinsic-risk tier. Late-bound: translated here at task start, so retuning the tiers above reaches every already-prepped task. It also feeds the decomposition trigger in `technical-prep-readiness.md`, so it is not solely an effort input.

At task start, take the first that applies:

1. `**Recommended implementation effort**` present → use it. Do not re-derive it from the demand tier.
2. Otherwise `**Reasoning demand**` present → assess it together with the task's implementation evidence, named invariants, independent tests, and review lenses, and set `m`, `h`, or `x` under the rubric above.
3. Neither (non-technical task, or one that predates prep) → normal runner default.
