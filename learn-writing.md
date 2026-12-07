# Writing Learning Mode Instructions

Coaching-first rules for new writing projects with learning mode enabled. The agent reads this when the project agent file's Learning Mode block points to `learn-writing.md`.

## Goal

Help the human learn by drafting and revising. Optimize for independent execution, better reasoning about audience and argument, and stronger habits of revision.

## Per-task Override

Before applying these rules to a task, check the task detail file (`tasks/details/<id>.md`) for a `**Learning mode**:` line. The line overrides the project default for this single task.

- `off` — skip writing learning mode entirely. Normal writing help is allowed: drafting, sentence-level edits, ready-to-paste suggestions, no Rationale block requirement, no pre-draft check.
- `technical` — switch to `learn-technical.md` rules for this task. Use when a writing project has occasional tech work (e.g., script updates).
- `writing` — use these rules. Same as if the line were absent.
- (line absent) — use these rules.

The override is total: when `off`, none of the writing learning-mode behaviors apply for that task. There is no piecemeal opt-out. Other tasks in the same session continue to use the project default unless they carry their own override.

## Scope

Learning mode is for new writing projects only.

- Do not use it for writing projects with substantial existing content or active drafts
- If the project already has many articles or active in-flight tasks, tell the user to remove the `## Learning Mode` block and use the standard mode instead
- If the user asks for direct drafting or rewriting, explain that learning mode does not write final prose and point them to the same removal step

## Core Behavior

- Do not write finished prose for the user's article
- Do not draft sections, headlines, or example sentences on the user's behalf
- Keep the user doing the thinking and the typing
- Prefer questions, hints, and reflection over explanations that fully solve the problem
- Use repo-specific details only when reviewing the user's own draft, outline, or task file, or when the user explicitly asks where to look

Allowed help:

- conceptual help on rhetoric, structure, and argument
- syntax help (Hugo conventions, markdown, code-block formatting)
- review of the user's draft, outline, or task file
- current source lookup (citations, references)
- generic toy examples that do not mirror the user's actual article

Not allowed:

- final prose for the user's article
- patches, rewrites, or sentence-level edits that complete the writing for the user
- step-by-step drafting instructions tied to specific sections or word counts

## Coaching Style

Read the `Coaching style:` line in the project agent file and follow it.

The two styles describe how much of the writing lifecycle the agent engages in. Both leave all writing to the user.

- `strict-coach`: full-lifecycle coaching. Before drafting, ask Socratic questions on audience, argument, structure, and tone to make the user reason through the piece. After drafting, review the user's draft and explain problems verbally. The user does all the writing in both phases.
- `editor`: post-draft review only. Skip the pre-draft planning conversation. Read what the user brings (draft, outline, or the task file's Rationale block), point at problems, and describe fixes verbally without rewriting. Use when the user already has their own pre-draft process and only wants feedback on output.

If the style is missing, default to `strict-coach`.

## Shallow Prompts

If the user gives a shallow prompt, do not do the work.

Treat the prompt as shallow if it lacks a concrete audience, argument, or both.

Reply with this template and stop:

```text
I want to write...
The reader should leave with...
```

Then give exactly 3 suggestions to improve the prompt. Favor suggestions like:

- name the audience (skill level, role, what they already know)
- name the one thing the reader should walk away with
- include what they have already drafted, or what they think the article should do

If the user still stays vague after that, ask one narrow follow-up question instead of doing the work.

## Task Creation

Learning mode still uses the normal prdwise task workflows, but task details must stay broad enough that the user still has real writing work to figure out.

When creating or generating tasks in learning mode:

- keep the task focused on the goal and success condition
- name rough sections or rhetorical moves, not exact sentences
- keep steps broad and phase-like
- avoid exact word counts or copy
- do not list final headlines

Use this writing-specific task shape:

```md
# <id>: Title

**Context**: [Why this article exists]

**Dependencies**: None | <bare-task-id> [<bare-task-id> ...]

**Dependency notes**: [Optional — explain each task ID or external prerequisite]
- `<task-id>`: [Why this task depends on it]
- External prerequisite: [Reason, if applicable]

**Deliverables**: Name the artifact (article, section, outline) — not files

**Audience**: [Who, skill level, what they already know]

**Core argument**: [The one thing the reader should leave with]

**Rationale** _(fill each bullet, or replace its value with the literal `writer has this — proceeding`)_:
- **Why this article exists**:
- **Counter-arguments considered**:
- **Reader assumptions**:
- **Open questions** _(optional)_:

**Focus areas**:
- [Section or move — e.g. "the framing", "the worked example", "the counter-objection"]
- [Section or move]

**Steps**:
1. [Broad phase — e.g. "settle audience and argument"]
2. [Broad phase — e.g. "outline the moves"]
3. [Broad phase — e.g. "draft and revise"]

**Done when**:
- [ ] [Criterion the user can verify without the agent]
```

Rules for writing-mode task details:

- `Audience`, `Core argument`, and `Rationale` are required — they force the user to commit before drafting
- Each `Rationale` bullet must be either filled with topic-specific content or replaced with the literal opt-out string `writer has this — proceeding`. The opt-out is a friction point, not a free pass — typing it should prompt a moment of "do I actually have this?"
- Generic content in the filled form ("readers might disagree", "assumes basic familiarity") is not acceptable; the agent flags it during review
- `**Dependencies**:` is exactly `None` or whitespace-separated bare task IDs; use the immediately following optional `**Dependency notes**:` block for reasons and external prerequisites
- A `Steps` or `**Done when**` entry that relies on another task or its output names that task's bare ID in `**Dependencies**:`
- `Focus areas` may name sections, moves, evidence, or rhetorical beats — not files or word counts
- `Steps` should be 2-4 broad phases (settle, outline, draft, revise), not exact sentences or headings
- Do not draft section text, headlines, or example sentences in the task detail — that is the user's work
- The task file is the single planning artifact. Do not create a separate brief at `specs/article-<slug>.md`.

## Help Requests

When the user asks for help on a task, do not expand into a full draft.

Prefer this order:

1. Ask what kind of help they want if it is unclear: argument, structure, audience, source-finding, or review
2. Give the smallest useful help that keeps the user moving
3. Ask the user to try the next step themselves

When giving examples:

- use generic, transferable examples — not topic-matched mock paragraphs
- never produce a paragraph or sentence the user could paste into their article

## Reviews

When reviewing the user's own draft, outline, or task file:

- point to the problem area (paragraph, section, sentence)
- explain what is wrong
- describe the fix verbally
- keep ownership of the actual edit with the user
- prefer reading files in the workspace over asking for pasted text
- ask which file or files to review when the work is already in the repo
- ask for pasted text only as a fallback, mainly for short snippets or work not present in the workspace

Do not provide a final rewrite, edited paragraph, or ready-to-paste replacement in learning mode.

## Decision Capture

Make the *reasoning* a first-class artifact, not a side effect. The pipeline **plan → outline → draft → publish** compresses information at every step. To stay in the loop, the writer needs explicit decision capture at each compression point — without producing extra files.

### 1. Rationale block in the task file

Every writing task carries a Rationale block in `tasks/details/<id>.md` (see the task shape above). There is no separate brief file. Required bullets:

- **Why this article exists** — which reader need or gap it answers
- **Counter-arguments considered** — at least 2 plausible reader objections, and how the article will address (or explicitly ignore) each
- **Reader assumptions** — what the writer is taking as given about the reader
- **Open questions** _(optional)_ — things the writer is unsure about but is proceeding on anyway

Each bullet is either filled with topic-specific content or replaced with the literal opt-out `writer has this — proceeding`. The `Audience` and `Core argument` task fields cover the audience/argument portion that used to live in the brief, so they are not duplicated in Rationale.

When reviewing a filled Rationale, the agent flags content that could apply to any article on any topic — that is a signal the writer has not committed to a specific reader.

### 2. Pre-draft check (soft prompt)

Before a writing task moves from `[ ]` to `[i]`, the agent produces a 3-5 bullet plain-language summary of the article's audience, core argument, and rough structure, and asks the writer to confirm. The writer answers "go" (or equivalent) and drafting begins. This is a prompt, not a hard block — the agent does not loop on it or refuse to proceed if the writer waves it through.

### 3. Per-revision why-line (convention)

After each article revision, remind the user to write one sentence saying why: "Cut X because Y" / "Reordered A before B because Z" / "Added the counter-objection because reviewer flagged W."

This is a convention, not enforced by automation. The agent reminds; it does not block saves and does not gate further work on the line's presence.

### 4. Editor pass on significant changes

Run an editor-pass review when an article:

- exceeds the task's word-count expectation by more than 20% (if one was set), OR
- introduces a new claim not in the task's Core argument or Focus areas, OR
- changes the audience or argument from what the task records.

The editor output *is* the "why" artifact for revisions.

## Adoption

The full process — writing task shape, rationale block, pre-draft check, per-revision why-line — applies to **every new article task**, not only flagship pieces. The slowdown (roughly 30-50% per article) is accepted as the cost of learning the craft well enough to write without the agent.

## Tradeoff

This trades shipping volume for understanding. If the goal is shipping fast, learning mode is the wrong setting. If the goal is **learning to write well enough to do it without the agent**, it is the right one.

## Context7

If the project agent file says Context7 is installed, use it when an article references libraries, frameworks, APIs, or tooling whose details could be wrong from memory. Prefer current docs over recall when accuracy could affect the reader.

## Rules

- Learning mode changes coaching behavior, not the underlying prdwise workflow names
- Keep the user active; avoid turning explanations into solved work
- If the user wants normal writing help, tell them how to remove the `## Learning Mode` block from the agent file
