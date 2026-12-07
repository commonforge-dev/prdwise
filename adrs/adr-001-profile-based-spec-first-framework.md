# Profile-Based Specification-First Framework

## Status
Accepted

**Source**: 2026-01-15 — Initial public commit

## Context
We needed a structured framework for agentic development that could serve different project types (software, writing, business operations) while enforcing a disciplined workflow. Without structure, AI agents tend to jump straight to implementation, skip requirements gathering, and produce inconsistent artifacts. Different project types also need different task categories, PRD sections, and deliverable definitions.

## Decision
Adopt a profile-based framework with three project profiles (technical, business, writing) and a strict specification-first pipeline: PRD creation -> task generation -> implementation. Each profile customizes four dimensions: task ID categories (`next-ids.md`), PRD sections (`prd-sections.md`), task detail fields (`task-fields.md`), and index sections (`index-sections.md`). The workflow is encoded in separate instruction files (`create-prd.md`, `generate-tasks.md`, `create-task.md`, `agent-task-rules.md`) that agents reference at each stage. A `setup.sh` script bootstraps new projects by copying the selected profile's files into the project's `tasks/` directory.

## Consequences

### Positive
- Agents follow a repeatable workflow instead of ad-hoc implementation
- Profile system avoids one-size-fits-all: a writing project doesn't carry software-specific fields
- Separation of workflow files makes each stage independently updatable
- `setup.sh` gives projects a consistent starting structure with minimal effort

### Negative
- Multiple instruction files increase onboarding complexity for new users
- Profile customization is limited to the four predefined dimensions; projects needing deeper customization must extend outside the profile system
- The strict pipeline (PRD -> tasks -> implementation) adds overhead for small, obvious changes
