# User Defaults

Place customized templates here. `setup.sh` uses them instead of the built-in templates.

Supported files:
- `<profile>/tech-stack.md` - overrides `profiles/<profile>/tech-stack-template.md` (`<profile>` is `technical`, `writing`, or `business`)
- `AGENT-INSTRUCTIONS.md` - overrides `templates/AGENT-INSTRUCTIONS-template.md` (all profiles)

If you customize `AGENT-INSTRUCTIONS.md`, keep the required placeholders from the template (setup stops if any is missing):
- `[PATH]`
- `[PROFILE]`
- `[LEARNING_MODE_BLOCK]`
- `[CONTEXT7_BLOCK]`
- `[COMMENT_STYLE_BLOCK]`
- `[TECHNICAL_PREP_BLOCK]` (on its own line)
- the `Tasks dir:` line

Example:
```bash
mkdir -p defaults/business
cp profiles/business/tech-stack-template.md defaults/business/tech-stack.md
# Edit defaults/business/tech-stack.md with your preferred defaults
```
