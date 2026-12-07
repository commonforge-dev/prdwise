# Beginner Setup Guide

Complete walkthrough for users new to prdwise or coding with AI (agentic editors)

## What is prdwise?

AI coding assistants lose context between sessions. You explain your project, make progress, then start over next time. prdwise fixes this with markdown files that preserve state and structure work for how AI agents actually operate.

## How It Works

```
Spec (what to build) → Tasks (small pieces) → State (where you left off)
```

1. **Spec first** - Write a Product Requirements Document (PRD) defining what you're building
2. **Break it down** - Generate focused tasks sized for AI context windows
3. **Track state** - Each task file records progress, so sessions resume instantly
4. **Implement** - Work task by task with full context preserved

## Why It Matters

- **Session continuity** - Task state files capture exactly where you left off; agents resume without re-explaining
- **Token efficiency** - Short task IDs (`b45`) and lazy loading (`details/` folder) mean you only pay for what you need
- **Agent-managed overhead** - Agents handle the ID generation (`+5` increments) and file management. You just describe the work
- **Load on demand** - Index lists all tasks; details load only when needed

## Installation Walkthrough

### Install Git

First, install Git if you don't have it:

- **Windows:** Download installer from [official downloads page](https://git-scm.com/downloads)
- **Mac:** Use Homebrew (`brew install git`) or run `xcode-select --install`
- **Linux:** Install via package manager:
  ```bash
  # Ubuntu/Debian
  sudo apt-get install git

  # Fedora
  sudo dnf install git

  # Arch
  sudo pacman -S git
  ```

Verify installation:
```bash
git --version
```

For detailed instructions, see the [official installation guide](https://git-scm.com/book/en/v2/Getting-Started-Installing-Git).

Your own project can use any version control, or none. Git is only needed to download and update prdwise.

### Where to Clone

**Shared location (recommended):**
```bash
git clone https://github.com/commonforge-dev/prdwise.git ~/.prdwise
```

This installs prdwise once and all your projects can use it.

**Per-project:**
```bash
cd your-project
git clone https://github.com/commonforge-dev/prdwise.git prdwise/
```

This installs prdwise inside your project. Useful if you need different versions per project.

### Run Setup

Navigate to your project directory and run the setup script:

```bash
cd ~/your-project
~/.prdwise/setup.sh      # global install
# or: ./prdwise/setup.sh  # per-project install
```

The script will:

1. **Create directory structure:**
   - `tasks/` - Where task tracking happens. Setup asks whether to keep it in the project (default) or in a separate folder given as an absolute path, and records the answer as `tasks_dir=` in `.prdwise` at the project root. A separate folder keeps task changes out of the project, but anyone else working on it then needs both folders.
   - `specs/` - Where you define what to build (PRDs)
   - `docs/` - Project documentation

2. **Set up task tracking:**
   - `tasks/index.md` - List of active tasks
   - `tasks/next-ids.md` - ID allocation for different task types
   - `tasks/details/` - Individual task specifications with state

3. **Configure tech stack:**
   - `docs/tech-stack.md` - **Critical:** Tells the AI what tools you use (prevents hallucinations). The template depends on the profile: software stack (technical), publishing and citation tools (writing), or documents, services, and conventions (business). Your own version in `defaults/<profile>/tech-stack.md` is used instead when present.

4. **Copy templates:**
    - `CLAUDE.md` - Instructions your AI reads to understand prdwise
    - Optional learning-mode block for new projects where you want coaching instead of done-for-you implementation
    - Optional Context7 block so the agent knows current docs are available

5. **Install T CLI:**
    - Prompts to add `~/.prdwise/scripts` to your PATH
    - Allows zero-token task management

If you enable learning mode during setup, the script asks for different coaching styles depending on the project profile. Learning mode is for new projects only.

Technical profile:
- `strict-coach` is full-lifecycle: Socratic questions on design before code, helps during, reviews after
- `guided-practice` is the default; skips the heavy Socratic phase. Hints, toy examples, debugging help, and docs-first help during implementation
- `reviewer-mode` is post-code review only. You implement first; the agent reviews files and explains fixes verbally

Writing profile:
- `strict-coach` is full-lifecycle: pre-draft Socratic questions on audience and argument, plus review of your drafts after
- `editor` is post-draft review only. Skips the planning conversation; you bring a draft, outline, or brief and the agent reviews it

Business profile:
- setup does not offer learning mode

For mixed projects (e.g., a writing project with occasional script work), you can override learning mode on a per-task basis with a `**Learning mode**:` line in the task detail header. See `docs/enable-learning-mode.md`.

## What Gets Created

```
your-project/
├── CLAUDE.md              # Agent instructions
├── tasks/
│   ├── index.md          # Active tasks list
│   ├── next-ids.md       # ID allocation
│   └── details/          # Task specifications
├── specs/                # PRDs go here
└── docs/
    └── tech-stack.md     # Your tech stack
```

## First Task Walkthrough

### Example Session

```
You: New feature: Add user authentication

AI: I'll create a task for this. Reading tasks/next-ids.md...
    Created tasks/details/f12.md with:
    - OAuth2 integration steps
    - Database schema changes
    - API endpoint modifications

You: [Next day] Let's continue f12

AI: Reading tasks/details/f12.md...
    State: Step 2 of 4 complete. Database schema done.
    Resuming with API endpoint modifications.
```

No re-explaining. No lost context. Just continue.

### Creating a PRD

For larger projects, start with a PRD:

```
You: New project: Build a CLI tool that manages TODO lists with priorities and due dates

AI: I'll create a PRD for this. Reading ~/.prdwise/create-prd.md...
    [Guides you through defining the project]
    Created specs/prd-todo-cli.md
```

### Generating Tasks from PRD

Once you have a PRD, break it into tasks:

```
You: Generate tasks from specs/prd-todo-cli.md

AI: Reading ~/.prdwise/generate-tasks.md...
    Created 8 tasks:
    - f15: Core TODO data structures
    - f20: Add command implementation
    - f25: List/filter commands
    ...
```

### Working with Task State

Task files include state headers that track progress:

```markdown
# f12: Add user authentication
State: Step 2 of 4 - Database schema complete

## Progress
- [x] Research OAuth2 providers
- [x] Design database schema
- [ ] Implement API endpoints
- [ ] Add frontend integration
```

The AI reads this and knows exactly where to continue.

## Zero-Token Task Management

Use the `T` CLI to manage tasks without spending tokens or waiting for an agent:

```bash
T l        # List active tasks
T d b45    # Show details for task b45
T e b45    # Edit task b45 in your editor
T s b45    # Check current state/progress
T h        # Show all commands
```

This keeps your context window clean and your wallet happy. The agent focuses on doing the work, while you manage the plan for free.

## Specialized Workflows

Beyond features and bug fixes, prdwise includes workflows for common tasks:

- **[Debugging](../workflows/debugging-workflow.md)** - Systematic root cause analysis
  - Reproduce the issue
  - Form hypotheses
  - Test systematically
  - Verify the fix

- **[Data Analysis](../workflows/data-analysis-workflow.md)** - Reproducible analysis
  - Load and validate data
  - Explore patterns
  - Create visualizations
  - Document findings

- **[Visualization](../workflows/visualization-workflow.md)** - Create diagrams
  - Choose appropriate chart types
  - Generate code
  - Refine visuals

## Editor Integration
Use the setup.sh script to create an agent file for your agentic editor

## Start Building

You're ready! Tell your AI what you want to build:

| What you want | Tell your AI |
|---------------|--------------|
| New project | "New project: Build a CLI tool that..." |
| New feature | "New feature: Add dark mode support" |
| Bug fix | "New task: Fix the login timeout bug" |

Your AI will read the prdwise instructions and guide you through the process.

## Learn More

- [File Reference](file-reference.md) - All prdwise files explained
- [Task Management Guide](../task-management-guide.md) - Full explanation with rationale
- [Standards](../standards.md) - Spec-first workflow guidelines
