# Enable Learning Mode

Turn on learning mode for new projects where you want coaching instead of done-for-you implementation or drafting.

## What It Changes

Learning mode makes the agent act more like a coach than a doer.

- does not write task-specific implementation code or final task prose
- keeps task files broad so the learner still has to design and build
- pushes shallow prompts back to the user with a short rewrite template
- allows concept help, syntax help, debugging hints, reviews, and toy examples
- can use Context7 for current docs when installed
- when reviewing work, prefers reading workspace files and uses pasted text as a fallback

Use it when the goal is to learn by building or drafting. Skip it when you want the agent to do the work for you.

Treat it as a setup-time choice for new projects, not as something to turn on for an existing codebase.

## Important Scope Limit

Learning mode is for new projects only.

- Do not enable it for existing codebases
- Do not enable it for projects already in flight
- If you need direct implementation help later, manually remove the `## Learning Mode` block from your agent file

## New Projects

`setup.sh` can enable learning mode during project setup for technical and writing projects.

Business projects should use the standard mode. Setup does not offer learning mode for that profile.

If you say yes, setup will ask for a coaching style based on the selected profile:

Each style describes how much of the work lifecycle the agent engages in. All leave the actual typing or writing to you.

Technical projects:
- `strict-coach` - full-lifecycle: Socratic questions on design before code, help during implementation, review after
- `guided-practice` - default. Skips the heavy pre-code Socratic phase. Nudges, syntax help, debugging help during implementation; reviews after when asked
- `reviewer-mode` - post-implementation review only. You implement first; the agent reads files and explains fixes verbally

Writing projects:
- `strict-coach` - full-lifecycle: pre-draft Socratic questions on audience and argument, plus review of your drafts after
- `editor` - post-draft review only. Skips the planning conversation. You bring a draft, outline, or brief; the agent reviews and explains improvements verbally

Setup also asks whether Context7 is installed. If it is, the generated agent file will tell the agent to use it when current docs matter.

## Manual Enablement

For a new technical or writing project that already has an agent file, add the appropriate block after the `Profile:` line.

For technical projects:

```md
## Learning Mode

Read `[PATH]/learn-technical.md` before creating PRDs, creating tasks, generating tasks, or giving implementation help.

Scope: new projects only
Coaching style: guided-practice
```

For writing projects:

```md
## Learning Mode

Read `[PATH]/learn-writing.md` before creating PRDs, creating tasks, generating tasks, or giving writing help.

Scope: new projects only
Coaching style: strict-coach
```

Replace `[PATH]` with your prdwise path, for example `~/.prdwise`.

Valid `Coaching style:` values depend on the profile:

- technical: `strict-coach`, `guided-practice`, `reviewer-mode`
- writing: `strict-coach`, `editor`
- business: do not enable learning mode

For writing projects, use `strict-coach` or `editor` instead of `guided-practice`.

If Context7 is installed, also add:

```md
## Documentation Tools

Context7 is installed. Use it for current library, framework, API, and tooling docs when accuracy matters.
```

## Per-task Override

A task can opt out of learning mode (or switch to a different mode) by adding a `**Learning mode**:` line to its detail header. Useful for cross-domain tasks — e.g., updating a build script in a writing project, or writing release notes in a technical project.

Values:
- `off` — skip learning mode entirely for this task
- `writing` — use writing learning-mode rules (`learn-writing.md`)
- `technical` — use technical learning-mode rules (`learn-technical.md`)

If the line is absent, the project default applies. The override is total — when `off`, no learning-mode behavior applies for that task.

Example, in a writing project where you need to fix a shell script:

```md
# t1: Add date filter to Articles.sh

**Status**: pending
**Learning mode**: off

**Context**: ...
```

Other tasks in the same session continue to use the project default.

## Shallow Prompt Behavior

If the user starts with a vague request, learning mode should not continue with the work.

It should ask the user to rewrite the prompt with:

```text
I want to...
It should be done when...
```

Then it should give 3 suggestions for improving that prompt.

## Verify

Learning mode is active when:

- your project agent file includes the `## Learning Mode` block
- the block points to `learn-technical.md` (technical projects) or `learn-writing.md` (writing projects)
- the block includes `Scope: new projects only`
- the block includes a `Coaching style:` line

Quick check:

1. Ask the agent for help on a new project task.
2. Confirm it does not write task-specific code or final task prose for you.
3. Confirm task details stay broad and avoid exact file-level implementation guidance.
4. Give it a vague prompt and confirm it asks for the short rewrite template instead of doing the work.

## Custom Defaults

If you maintain your own `defaults/AGENT-INSTRUCTIONS.md`, add the same learning-mode and Context7 blocks there so future setup runs keep the behavior.

## Token Cost

Standard projects should not pay for learning mode.

- if learning mode is off, the project agent file should not contain the learning-mode block
- if Context7 is not installed, the project agent file should not contain the Context7 block
- the normal `create-task.md` and `generate-tasks.md` flows stay unchanged; learning mode only changes how the agent uses them
