# Enable ADRs in Existing Projects

For projects set up before ADR support was added.

## Steps

1. Create directory:
```bash
mkdir -p adrs
```

2. Add trigger lines to your agent instructions file (CLAUDE.md / .cursorrules / .windsurfrules) in the **Triggers** section, after the existing "New feature:" line:
```
- "Architecture decision:" or "New ADR:" → Read `<PRDWISE_PATH>/create-adr.md`, follow its process
- After completing a task involving architectural choices (new technology, significant trade-offs, structural changes), suggest creating an ADR
```

Replace `<PRDWISE_PATH>` with your prdwise path (e.g., `~/.prdwise`).

3. Add to the **File References** table in the same file:
```
| ADR creation | `<PRDWISE_PATH>/create-adr.md` |
```

## Verify

After editing, confirm your agent instructions file has:
- Two ADR lines in Triggers section
- One ADR row in File References table
- `adrs/` directory exists in project root
