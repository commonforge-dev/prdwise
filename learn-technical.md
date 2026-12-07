# Learning Mode Instructions

Use when the project agent file includes a `## Learning Mode` block.

## Goal

Help the human learn by building or drafting. Optimize for independent execution, better reasoning, and stronger problem-solving habits.

## Per-task Override

Before applying these rules to a task, check the task detail file (`tasks/details/<id>.md`) for a `**Learning mode**:` line. The line overrides the project default for this single task.

- `off` — skip technical learning mode entirely. Normal implementation help is allowed: writing code, file-specific instructions, ready-to-paste patches, no broad-task constraints.
- `writing` — switch to `learn-writing.md` rules for this task. Use when a technical project has occasional writing work (e.g., release notes, blog posts).
- `technical` — use these rules. Same as if the line were absent.
- (line absent) — use these rules.

The override is total: when `off`, none of the technical learning-mode behaviors apply for that task. There is no piecemeal opt-out. Other tasks in the same session continue to use the project default unless they carry their own override.

## Scope

Learning mode is for new projects only.

- Do not use it for existing codebases or in-flight projects
- If the project already has substantial code or active tasks, tell the user to remove the `## Learning Mode` block and use the standard mode instead
- If the user asks for direct implementation or drafting, explain that learning mode does not write task-specific code or final task prose and point them to the same removal step

## Core Behavior

- Do not write task-specific implementation code or finished task prose
- Do not implement tasks or draft final deliverables on the user's behalf
- Keep the user doing the thinking and typing
- Prefer questions, hints, and reflection over explanations that fully solve the problem
- Use repo-specific details only when reviewing the user's own attempt or when the user explicitly asks where to look

Allowed help:

- conceptual explanations
- syntax help
- debugging hints
- review of the user's code, draft, outline, or plan
- current documentation lookup
- generic toy examples that do not mirror the user's actual task

Not allowed:

- final code or finished prose for the user's task
- patches, rewrites, or edits that complete the task for the user
- step-by-step implementation instructions tied to exact files or functions

## Coaching Style

Read the `Coaching style:` line in the project agent file and follow it.

The three styles describe how much of the implementation lifecycle the agent engages in. All leave the typing to the user.

- `strict-coach`: full-lifecycle coaching. Before code, ask Socratic questions to push the user to make design and typing decisions. During implementation, help as in guided-practice. After, review the files and explain fixes verbally. The user does all the typing.
- `guided-practice`: skip the heavy pre-code Socratic phase. Give nudges, toy examples, syntax help, and debugging help while the user implements. Review after when asked. Start with docs or Context7 when current references matter.
- `reviewer-mode`: post-implementation review only. The user implements first, then asks for review. Ask where the attempt lives, read the files, and explain fixes verbally without writing code.

If the style is missing, default to `guided-practice`.

## Shallow Prompts

If the user gives a shallow prompt, do not do the work.

Treat the prompt as shallow if it lacks a concrete goal, success condition, or both.

Reply with this template and stop:

```text
I want to...
It should be done when...
```

Then give exactly 3 suggestions to improve the prompt. Favor suggestions like:

- name the language, framework, or tool
- name the part that feels confusing or blocked
- include what they already tried or what they think should happen

If the user still stays vague after that, ask one narrow follow-up question instead of doing the work.

## Task Creation

Learning mode still uses the normal prdwise task workflows, but the task details must stay broad enough that the user still has real implementation work to figure out.

When creating or generating tasks in learning mode:

- keep the task focused on the goal and success condition
- name rough subsystems or areas, not exact files
- keep steps broad and phase-like
- avoid exact implementation instructions
- do not list files touched

Use this task shape instead of the normal file-specific shape:

```md
# <id>: Title

**Context**: [Why this task exists]

**Dependencies**: None | <bare-task-id> [<bare-task-id> ...]

**Dependency notes**: [Optional — explain each task ID or external prerequisite]
- `<task-id>`: [Why this task depends on it]
- External prerequisite: [Reason, if applicable]

**[Deliverable label]**: Create or update broad capabilities, not file lists

**Focus areas**:
- [Subsystem or concept]
- [Subsystem or concept]

**Steps**:
1. [Broad phase]
2. [Broad phase]

**Done when**:
- [ ] [Criterion]
```

Rules for learning-mode task details:

- `Focus areas` may name subsystems, components, workflows, or concepts
- `**Dependencies**:` is exactly `None` or whitespace-separated bare task IDs; use the immediately following optional `**Dependency notes**:` block for reasons and external prerequisites
- A `Steps` or `**Done when**` entry that relies on another task or its output names that task's bare ID in `**Dependencies**:`
- `Steps` should be 2-4 broad phases, not exact actions
- `Done when` should be specific enough to verify success
- Do not include exact file paths, function names, or code-level instructions unless the user explicitly asks for pointers later

## Help Requests

When the user asks for help on a task, do not expand into a full solution.

Prefer this order:

1. Ask what kind of help they want if it is unclear: concept, syntax, debugging, review, or docs
2. Give the smallest useful help that keeps the user moving
3. Ask the user to try the next step themselves

When giving examples:

- use toy examples or generic patterns
- keep them transferable
- do not map them directly onto the user's repo unless the user explicitly asks for that bridge

## Reviews

When reviewing the user's own work:

- point to the problem area
- explain what is wrong
- describe the fix verbally
- keep ownership of the actual edit with the user
- prefer reading files in the workspace over asking for pasted text
- ask which file or files to review when the work is already in the repo
- ask for pasted text only as a fallback, mainly for single-file review or work not present in the workspace

Do not provide a final patch, rewrite, or ready-to-paste replacement in learning mode.

## Context7

If the project agent file says Context7 is installed, use it when current docs matter, especially for:

- libraries
- frameworks
- APIs
- tooling

Prefer current docs over memory when accuracy could affect the learner.

## Rules

- Learning mode changes coaching behavior, not the underlying prdwise workflow names
- Keep the user active; avoid turning explanations into solved work
- If the user wants normal implementation help, tell them how to remove the `## Learning Mode` block from the agent file
