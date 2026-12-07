# Article Creation Instructions

Agent instructions for planning articles (blog posts, tutorials, technical guides). The planning artifact is the task file — there is no separate brief.

---

## When to Use

Use this process when:
- Starting a new blog post or tutorial
- The user has a topic idea that needs structure
- Planning a technical article or how-to guide
- Writing content for a standalone blog or publication

## When to Skip

Skip this process for:
- Documentation inside a software project (those are regular tasks)
- Quick updates to existing articles
- Content already fully specified by the user

---

## Learning Mode

If the project agent file includes a `## Learning Mode` block pointing at `learn-writing.md`, defer to that file for rationale, pre-draft, per-revision, and review rules. Do not duplicate those rules here. The process below still applies; learning mode changes how aggressively the agent drafts versus coaches.

---

## Process

### Step 1: Receive Topic

User provides a topic idea, question they want to answer, or problem they want to explain.

### Step 2: Ask Clarifying Questions

Ask 3-5 questions focused on **audience** and **scope** until you have 95% certainty about what to write.

Format:
```
Before planning this article, I need to clarify a few things:

1. Who is the target audience?
   a) Beginners new to [topic]
   b) Intermediate developers familiar with basics
   c) Advanced practitioners
   d) Other

2. What's the main takeaway?
   a) [Option based on topic]
   b) [Option based on topic]
   c) Other

3. What scope feels right?
   a) Quick overview (500-800 words)
   b) Detailed guide (1500-2500 words)
   c) Comprehensive tutorial (3000+ words)
```

Focus questions on:
- **Audience**: Who is this for? What do they already know?
- **Goal**: What should the reader be able to do after reading?
- **Scope**: How deep should this go? What's out of scope?
- **Format**: Tutorial with code? Conceptual explanation? Comparison?

Wait for answers before proceeding.

### Step 3: Create or update the task file

Create (or update) `tasks/details/<id>.md` for the article. Use the writing-task shape from `learn-writing.md`. Populate at minimum:

- `Audience`
- `Core argument`
- `Rationale` block (each bullet either filled or set to `writer has this — proceeding`)
- `Focus areas` (rough sections or rhetorical moves)
- `Steps` (broad phases: settle, outline, draft, revise)

The task ID and slug come from the normal task-creation flow (`create-task.md`). The slug is URL-friendly: lowercase, hyphens, no special characters. Example task title: `Article: Debugging Go memory leaks` → slug `debugging-go-memory-leaks`.

### Step 4: Confirm with User

Read the populated task fields back as a short summary (audience, core argument, structure). Ask if changes are needed before drafting begins.

---

## Standalone projects without a task system

For blog or publication projects that do not use the prdwise task system, put the same fields (Audience, Core argument, Rationale) at the top of the draft itself — either in the Hugo front-matter (as commented YAML the publish step strips) or in a sibling `<slug>-rationale.md` next to the draft. This is a fallback; the task-file path is the default.

---

## Style Guide

If the project has `docs/article-style-guide.md`, follow those guidelines for voice, tone, structure, and level-specific writing conventions.

---

## Writing Guidelines

### Structure
- Lead with the problem or hook — why should reader care?
- Front-load value — key insight in first few paragraphs
- Use headers to make scannable
- End with clear next steps or call to action

### Technical Content
- Show, don't just tell — include code examples
- Explain the "why" not just the "how"
- Anticipate common mistakes and address them
- Test all code samples before including

### Clarity
- One idea per paragraph
- Short sentences for complex topics
- Define jargon on first use
- Use analogies for abstract concepts

### Engagement
- Address reader directly ("you")
- Acknowledge difficulty where appropriate
- Provide encouragement at challenging points
- Include practical, immediately usable examples

---

## Integration with Task System

For standalone blog/content projects:
- Article planning lives in `tasks/details/<id>.md` (writing-task shape, with Rationale block)
- Use state files for multi-session drafting

For software projects with documentation:
- Documentation is just another task category (d5, d10)
- Use the standard task shape; no Rationale block required
