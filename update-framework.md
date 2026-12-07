# Update Framework Instructions

Apply prdwise features added since this project was last synced.

## Process

1. Read `.prdwise-version` at project root.
   - If missing or malformed: ask user for approximate setup date in `YYYY-MM-DD` form (or "show all"). Do not write the file yet.
2. Read `[PATH]/CHANGELOG.md`.
3. Determine cutoff date: `last-update-check` if present, else `setup-date`, else user-supplied date.
4. List CHANGELOG entries with date strictly after the cutoff.
5. Determine project profile from agent instructions file (`CLAUDE.md`/`.cursorrules`/`.windsurfrules`/`AGENTS.md`) — look for `Profile:` line. If not found, ask user.
6. Filter out entries whose `Profiles:` line excludes this project's profile. Entries without a `Profiles:` line apply to all profiles.
7. For each remaining entry, present to user: date, title, description, project-side action.
8. For each entry the user approves, apply the project-side action:
   - "add trigger" → edit the agent instructions file
   - "copy template" → copy from `[PATH]/templates/` or `[PATH]/defaults/` into `docs/`
   - "manual edit" → describe the edit, ask user to confirm before applying or to do it themselves
   - "none" → no-op (feature is auto-available via `[PATH]`)
9. After all entries processed (approved or declined), update `.prdwise-version`:
   - If file was missing, create it with `setup-date: <user-supplied>` and `last-update-check: <today>` plus the standard friendly header.
   - Otherwise, set `last-update-check` to today's date.

## Rules

- Do not auto-apply. Present each entry for confirmation.
- Do not modify `tasks/`, `specs/`, or `adrs/` content — only framework wiring (agent instructions, `docs/` templates, top-level dirs created by setup).
- If profile detection fails, ask the user rather than guessing.
- Update `last-update-check` only after walking the entry list, even if the user declined every entry.
- Use the current date from the `date` command — never make one up.
