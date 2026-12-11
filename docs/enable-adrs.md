# Enable ADRs in Existing Projects

For projects set up before ADR support was added.

## Steps

1. Create directory:
```bash
mkdir -p adrs
```

2. In your agent instructions file (CLAUDE.md / AGENTS.md / .cursorrules / .windsurfrules), add this line after the `Read …/agent-entry.md before:` line:
```
Also before "Architecture decision:" or "New ADR:", and after a task with architectural choices.
```

## Verify

After editing, confirm your agent instructions file has:
- The ADR line after the `agent-entry.md` pointer
- `adrs/` directory exists in project root
