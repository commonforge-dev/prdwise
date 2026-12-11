prdwise
==========

AI coding assistants lose context between sessions. You explain your project, make progress, then start over next time. prdwise fixes this with markdown files that preserve state and structure work for how AI agents actually operate.

Works with Claude Code, Cursor, Windsurf, and other AI-assisted editors.

## Why This Matters
- **Session continuity** - Task state files capture exactly where you left off; agents resume without re-explaining
- **Token efficiency** - Framework is designed to minimize context usage. Short task IDs (`b45`) and lazy loading (`details/` folder) mean you only pay for what you need.
- **Agent-managed overhead** - Agents handle the ID generation (`+5` increments) and file management. You just describe the work.
- **Load on demand** - Index lists all tasks; details load only when needed

## What Sets It Apart
Comparison to a few other frameworks

| Feature | prdwise | agent-os | spec-kit | Claude memory | Manual prompts |
|---------|---------|----------|----------|---------------|----------------|
| Session state | Per-task files | No | No | Global, implicit | Copy-paste |
| Dependencies | None (plain markdown) | Shell, YAML | GitHub | N/A | None |
| Task breakdown | Built-in workflow | Manual | Manual | No | No |
| Editor support | Any | Any | Any | Claude only | Any |
| Token efficiency | IDs + lazy loading | Config loading | No | No | No |

## Installation

Choose your path:
- **Experienced users:** [Quick setup guide](docs/setup-experienced.md)
- **New users:** [Beginner setup guide](docs/setup-beginners.md)
- **Existing project:** [Onboarding guide](docs/onboarding.md)
- **Add ADR support:** [Enable ADRs](docs/enable-adrs.md)
- **Learn by coaching:** [Enable learning mode](docs/enable-learning-mode.md)

## Tasks Location

Setup asks where task files live: `tasks/` inside the project (default) or a separate folder given as an absolute path. A separate folder keeps task changes out of the project, but anyone else working on the project then needs both folders. Setup writes the choice as `tasks_dir=` in `.prdwise` at the project root, and the `Tasks dir:` line in the agent instructions points to it; every `tasks/` path in prdwise files means that folder, and archives live in its `archives/YYYYMM/`. `scripts/T` reads `.prdwise`, and `T dir` prints the folder for other scripts. See [task-management-guide.md](task-management-guide.md) → Tasks Location.

## Learning Mode

Learning mode is an opt-in setup choice for new projects where you want coaching instead of done-for-you work.

- **Technical projects:** `strict-coach`, `guided-practice`, `reviewer-mode`
- **Writing projects:** `strict-coach`, `editor`
- **Business projects:** standard mode only

Use it when you want to learn by building or drafting. Do not enable it for existing or in-flight projects.

## Code Comment Verbosity

For technical projects, setup asks how verbose code comments should be and writes a matching `## Code Comments` section into the agent file:

- **None:** no comments by default, not even on exported symbols; only a fact the code, types, callers, and tests cannot convey
- **Minimal:** comment only the non-obvious "why"; no requirement numbers in code
- **Standard:** public-API doc comments plus "why" comments (default, recommended)
- **Explanatory:** document all public symbols and explain non-trivial logic (teaching/onboarding)

Every level keeps pure traceability (PRD requirement numbers) out of code — that belongs in the commit message and task file.

Every level also carries the same review rule: a comment never earns a review round of its own. A review whose only findings are comments passes; comment cleanups are raised only for a file that already carries a code finding in that round, so they are fixed while that file is being changed anyway.

## Workflows

prdwise includes structured workflows for common engineering tasks:

- **[Task Research](research-task.md)** - Research upcoming tasks while other work is in progress. Since research only reads the codebase (no code changes), it never conflicts with ongoing implementation — and when the task's turn comes, the groundwork is already done.
- **[Task Architecture Review](architect-task.md)** - Pre-implementation review of whether a task is architecturally sound. Edits task fields in place when gaps are fixable; surfaces blockers when reshaping is needed. Separate from research — invoke explicitly when a task involves new abstractions, cross-layer coupling, schema changes, or public API contracts.
- **[Task Prep](prep-task.md)** - Thin wrapper that runs architecture review then research on the same task, with a gate that stops if the architect pass surfaces blockers. For technical tasks it also records a vendor-neutral reasoning-demand tier ([reasoning-effort-map.md](reasoning-effort-map.md)); when the project's persisted setting is `required`, prep then applies the framework-only readiness policy.
- **[Update Framework](update-framework.md)** - Apply prdwise features added since this project was last synced. Diffs `.prdwise-version` against `CHANGELOG.md` and presents new entries for adoption.
- **[Debugging](workflows/debugging-workflow.md)** - Systematic root cause analysis and fix verification
- **[Data Analysis](workflows/data-analysis-workflow.md)** - Reproducible analysis and reporting
- **[Visualization](workflows/visualization-workflow.md)** - Creating clear diagrams and charts

## Implementation Readiness Packets

Technical setup asks `Require implementation-readiness packets? [y/N]`; only `y` or `Y` selects `required`, and Enter or any other response selects `off`. Setup persists a `## Technical Prep` block with `**Implementation readiness packets**: required` or `off` in generated agent instructions. Writing and business setup do not ask the question or add the block.

For `required` technical projects, task prep completes architecture review and research first, classifies reasoning demand, then reads [technical-prep-readiness.md](technical-prep-readiness.md) from the framework path. The policy produces a proceed/blocked Readiness gate and an Implementation Packet with scoped evidence and a recommended implementation effort. An `off` setting retains the prior prep behavior.

A second setup question persists a `**Readiness limits**` line controlling what happens to oversized tasks — `advisory` (default) records a size warning and a proposed split while prep still finishes, `blocking` stops prep until the task is decomposed or a written exception is recorded, and `none` skips the check. Limits never affect the separate rule that a task with an unresolved design decision is always blocked. Edit the line to change the mode or its two thresholds. Writing `<n> production files` instead of `<n> files` on that line leaves test files uncounted, which suits a project where changing a production file reliably drags its mirroring test file along; the default counts both. A mode word may also follow a single dimension — `**Readiness limits**: 6 production files blocking, 12 behaviors advisory` — so a project that has measured one dimension to predict its review cost and the other not can block on the predictive one while the other only warns; a dimension without its own mode uses the trailing one, so existing lines parse and mean exactly what they did before.

The policy is read from the framework only and is never copied into projects. It may propose decomposition but never automatically splits work or creates child tasks. Existing projects remain unchanged until they add the setting or rerun setup and merge the generated `<agent-file>.new` output.

## VCS Compatibility

Works with Git, Mercurial, or no version control. Plain markdown, no dependencies.

## Learn More

- [File Reference](docs/file-reference.md) - All prdwise files explained
- [Task Management Guide](task-management-guide.md) - Full explanation with rationale
- [Standards](standards.md) - Spec-first workflow guidelines
- [Technical Prep Readiness](technical-prep-readiness.md) - Framework-only, technical implementation-readiness policy
- [Changelog](CHANGELOG.md) - User-visible features added over time

## Development Helpers

| File | Purpose |
|------|---------|
| `scripts/Commit` | Generate and review Mercurial/Git commit messages and optional changelog entries; reject empty output, code fences, obvious AI commentary, and malformed entries before acceptance. Human review remains required. |
| `tests/commit-output.sh` | Exercise commit-helper validation and insertion with mocked AI and VCS commands. |

## Attribution

Draws from 
- [AI Dev Tasks](https://github.com/snarktank/ai-dev-tasks)
- [Caveman Compression](https://github.com/wilpel/caveman-compression)
- [Deliberate Agentic Development](https://github.com/Matt-Hulme/deliberate-agentic-development)
- [OpenAI Academy](https://academy.openai.com/).
- [Spec-Driven Development](https://github.blog/ai-and-ml/generative-ai/spec-driven-development-using-markdown-as-a-programming-language-when-building-with-ai/)
