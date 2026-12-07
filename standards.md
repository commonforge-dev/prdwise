# Development Standards & Agentic Workflow

Standard workflows for defining and implementing features, tailored for agentic development.

## 1. Specification-First Workflow

Before writing code for a significant feature or new application, create a specification file in `specs/`.

### Structure

Create a markdown file (e.g., `specs/feature-name.md`) with:

1. **Goal**: High-level user story and business value
2. **User Stories**: Detailed scenarios (Gherkin or bullet points)
3. **Data Model**: Schema changes (SQL, structs, or types)
4. **API Contract**: Endpoints, methods, request/response examples
5. **Non-Functional Requirements**: Performance, security, constraints

## 2. Agentic Development Prompt

Use this template when tasking an AI agent with implementation:

```text
You are an expert software engineer adhering to the project standards.

**Context**:
1. **Tech Stack**: Refer to `docs/tech-stack.md` (or the Tech Stack section in CLAUDE.md)
2. **Task**: Implement the feature described in `specs/<feature_name>.md`

**Instructions**:
- Read the specification carefully
- Plan the implementation steps (Data layer → Domain logic → API/UI)
- Follow the project's directory structure and conventions
- Use only the libraries defined in the tech stack
- Ensure all code is tested and follows project style guidelines

**Output**:
- Provide a brief plan
- Generate the code changes
```

## 3. General Guidelines

- **Code Style**: Follow the formatting and linting rules defined for your stack
- **Documentation**: Update `docs/` and `specs/` as requirements evolve
- **ADRs**: Record architectural decisions in `adrs/` — see `create-adr.md` for process
- **Testing**: Run project test suite before marking tasks complete
- **Validation**: Use linters and type checkers as defined in tech stack
- **Durable effects**: tests for state that must persist (file, record, DB row) read it back from its real store; an in-memory assertion alone passes even when the write is dropped
- **Boundary tests**: code that refuses input or gates execution (validators, permission/auth checks, command/argument parsing) has negative tests for bypass attempts (prefixes, quoting, encoding), each asserting denial
- **Reachability gate**: for a project whose build has a defined entrypoint, run a whole-program unreachable-symbol check appropriate to the language (e.g. Go `deadcode`, JS `knip`/`ts-prune`, Python `vulture`) as part of the standard verification gate. A requirement-bearing function unreachable from the entrypoint is not done, regardless of unit-test status — the compiler, linters, unit tests, and per-task review cannot see whole-program reachability, so an unwired-but-tested function looks healthy to all of them. A requirement is done when something reachable from the entrypoint exercises it, not when the code exists and a unit test passes.
- **Wiring stubs are tracked debt**: a deliberately deferred no-op/zero-value seam (one production does not call yet) must carry a greppable marker `// WIRING-STUB(owner: <task-id>): <what production should call this>` naming the open task that will wire it. "Zero open WIRING-STUB markers" is a precondition for declaring a milestone or PRD complete. A reachability gate catches *unreachable* code, but a reached-but-no-op stub is invisible to it; the marker is what makes that case findable.

## 4. Tech Stack Definition

Every project should define its tech stack. See `profiles/<profile>/tech-stack-template.md` for a template.
