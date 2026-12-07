#!/usr/bin/env bash
# Verify the configurable tasks directory: setup choices and T resolution.

set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

fail() {
    printf 'FAIL: %s\n' "$1" >&2
    exit 1
}

expect_file() { [[ -f "$1" ]] || fail "missing file: $1"; }
expect_dir() { [[ -d "$1" ]] || fail "missing dir: $1"; }
expect_grep() { grep -Fq -- "$1" "$2" || fail "$2 lacks: $1"; }
expect_match() { [[ "$2" == *"$1"* ]] || fail "$3"$'\n'"output: $2"; }

# Framework copy without the user's defaults/ override, so setup uses the
# built-in template.
FW="$TMP/fw"
mkdir -p "$FW"
cp -r "$ROOT/setup.sh" "$ROOT/templates" "$ROOT/profiles" "$FW/"
mkdir -p "$FW/defaults"
T="$ROOT/scripts/T"

export HOME="$TMP/home"
export EDITOR=true VISUAL=true
mkdir -p "$HOME"

# Business profile prompts: profile, output style, ADRs, Context7,
# tasks location (+ path lines), agent file, then three editor prompts.
run_setup() {   # <project dir> <framework dir> <tasks answers...>
    local project=$1 fw=$2
    shift 2
    mkdir -p "$project"
    {
        printf '3\n1\nn\nn\n'
        printf '%s\n' "$@"
        printf '4\nn\nn\nn\n'
    } | (cd "$project" && bash "$fw/setup.sh") 2>&1
}

# Setup: default choice.
P="$TMP/p-default"
run_setup "$P" "$FW" 1 > "$TMP/out-default"
POINTER='Tasks dir: `tasks_dir=` value in `.prdwise` at the project root, else `tasks/`'
expect_grep "$POINTER" "$P/AGENTS.md"
expect_grep 'tasks_dir=tasks/' "$P/.prdwise"
for d in details backlog cancelled archives; do expect_dir "$P/tasks/$d"; done
for f in index.md next-ids.md backlog/index.md; do expect_file "$P/tasks/$f"; done
[[ -e "$P/archives" ]] && fail 'default setup created project-root archives/'

# Setup: absolute path entered as ~/..., after a relative and a spaced attempt.
P="$TMP/p-abs"
OUT=$(run_setup "$P" "$FW" 2 'rel/tasks' "$HOME/has space" '~/work/abs-tasks/')
expect_match 'Path must be absolute' "$OUT" 'relative path was not rejected'
expect_match 'Path may contain only' "$OUT" 'spaced path was not rejected'
expect_grep "tasks_dir=$HOME/work/abs-tasks" "$P/.prdwise"
for d in details backlog cancelled archives; do expect_dir "$HOME/work/abs-tasks/$d"; done
expect_file "$HOME/work/abs-tasks/index.md"
[[ -e "$P/tasks" ]] && fail 'absolute setup created project tasks/'

# Setup: unwritable parent and a file in the path re-prompt before later questions.
mkdir -p "$TMP/readonly"
chmod 555 "$TMP/readonly"
printf 'x\n' > "$TMP/plainfile"
P="$TMP/p-unwritable"
OUT=$(run_setup "$P" "$FW" 2 "$TMP/readonly/tasks" "$TMP/plainfile/tasks" "$TMP/writable-tasks")
chmod 755 "$TMP/readonly"
expect_match "$TMP/readonly is not writable" "$OUT" 'unwritable parent was not rejected'
expect_match "$TMP/plainfile exists and is not a directory" "$OUT" 'file in path was not rejected'
[[ -e "$TMP/readonly/tasks" ]] && fail 'setup created tasks under an unwritable parent'
expect_grep "tasks_dir=$TMP/writable-tasks" "$P/.prdwise"
expect_dir "$TMP/writable-tasks/details"

# Setup: path inside the project warns.
P="$TMP/p-inside"
OUT=$(run_setup "$P" "$FW" 2 "$P/inner-tasks")
expect_match 'is inside this project' "$OUT" 'inside-project path did not warn'

# Setup: existing agent file -> .new; .prdwise still written.
P="$TMP/p-existing"
mkdir -p "$P"
printf '# Existing\n' > "$P/AGENTS.md"
OUT=$( { printf '3\n1\nn\nn\n2\n%s\nn\nn\nn\n' "$TMP/existing-tasks"; } | (cd "$P" && bash "$FW/setup.sh") 2>&1)
expect_file "$P/AGENTS.md.new"
expect_grep "tasks_dir=$TMP/existing-tasks" "$P/.prdwise"

# Setup: existing agent file with the default choice.
P="$TMP/p-existing-default"
mkdir -p "$P"
printf '# Existing\n' > "$P/AGENTS.md"
OUT=$( { printf '3\n1\nn\nn\n1\nn\nn\nn\n'; } | (cd "$P" && bash "$FW/setup.sh") 2>&1)
expect_file "$P/AGENTS.md.new"
expect_match 'Found existing AGENTS.md, so setup will not ask' "$OUT" 'existing-file notice missing at detection'
expect_match 'Merge the new instructions into your existing AGENTS.md' "$OUT" 'next steps do not say to merge .new'
expect_grep '# Existing' "$P/AGENTS.md"

# Setup: existing .prdwise with another value is kept and warns.
P="$TMP/p-existing-prdwise"
mkdir -p "$P"
printf 'tasks_dir=/kept/path\n' > "$P/.prdwise"
OUT=$(run_setup "$P" "$FW" 1)
expect_grep 'tasks_dir=/kept/path' "$P/.prdwise"
expect_match '.prdwise already exists with tasks_dir=/kept/path' "$OUT" 'differing .prdwise did not warn'

# Setup: override missing a required line or marker stops before any question.
for drop in 'Tasks dir:' '[TECHNICAL_PREP_BLOCK]'; do
    FW2="$TMP/fw2"
    rm -rf "$FW2"
    cp -r "$FW" "$FW2"
    grep -vF "$drop" "$FW2/templates/AGENT-INSTRUCTIONS-template.md" > "$FW2/defaults/AGENT-INSTRUCTIONS.md"
    P="$TMP/p-override"
    rm -rf "$P"
    if OUT=$(run_setup "$P" "$FW2" 1); then fail "setup accepted an override without $drop"; fi
    expect_match 'missing required placeholders' "$OUT" "override without $drop: no placeholder error"
    [[ -e "$P/AGENTS.md" ]] && fail "override without $drop: agent file written"
done

# Setup: override that lacks the guardrail exception warns
# for a separate folder.
FW3="$TMP/fw3"
cp -r "$FW" "$FW3"
grep -v 'configured Tasks dir' "$FW3/templates/AGENT-INSTRUCTIONS-template.md" > "$FW3/defaults/AGENT-INSTRUCTIONS.md"
OUT=$(run_setup "$TMP/p-override-guard" "$FW3" 2 "$TMP/override-guard-tasks")
expect_match 'no file-path exception for the configured Tasks dir' "$OUT" 'missing guardrail exception did not warn'

# T: absolute tasks dir with nested archives.
P="$TMP/t-abs"
TD="$TMP/t-abs-tasks"
mkdir -p "$P" "$TD/details" "$TD/archives/202607"
printf '# settings\ntasks_dir=%s\n' "$TD" > "$P/.prdwise"
printf -- '- [ ] a10 first\n' > "$TD/index.md"
printf '# a10: First\n\n**Dependencies**: x5\n' > "$TD/details/a10.md"
printf '# x5: Archived\n' > "$TD/archives/202607/x5.md"
OUT=$(cd "$P" && "$T" l)
expect_match 'a10 first' "$OUT" 'T l did not read the absolute tasks dir'
OUT=$(cd "$P" && "$T" m)
expect_match '202607' "$OUT" 'T m did not list nested archives'
OUT=$(cd "$P" && "$T" o)
expect_match 'READY' "$OUT" 'T o did not resolve archived dependency'
printf '\n## Architecture Review\n' >> "$TD/details/a10.md"
OUT=$(cd "$P" && "$T" pr) || fail 'T pr exited non-zero after listing a prepped task'
expect_match 'a10' "$OUT" 'T pr did not list the prepped task'
if OUT=$(cd "$P" && "$T" lm 199901 2>&1); then fail 'T lm accepted a missing month'; fi
expect_match "$TD/archives/199901" "$OUT" 'T lm error does not name the resolved archive dir'

# T: invalid value.
P="$TMP/t-invalid"
mkdir -p "$P"
printf 'tasks_dir=relative/dir\n' > "$P/.prdwise"
if OUT=$(cd "$P" && "$T" l 2>&1); then fail 'T accepted an invalid tasks_dir'; fi
expect_match 'invalid tasks_dir' "$OUT" 'invalid-value error missing'

# T dir: absolute path for an outside folder.
OUT=$(cd "$TMP/t-abs" && "$T" dir)
[[ "$OUT" == "$TD" ]] || fail "T dir printed '$OUT', expected '$TD'"

# T: no .prdwise -> ./tasks.
P="$TMP/t-default"
mkdir -p "$P/tasks/details"
printf -- '- [ ] b10 default\n' > "$P/tasks/index.md"
OUT=$(cd "$P" && "$T" l)
expect_match 'b10 default' "$OUT" 'T did not default to ./tasks'
OUT=$(cd "$P" && "$T" dir)
[[ "$OUT" == "$(cd "$P/tasks" && pwd)" ]] || fail "T dir printed '$OUT' for the default layout"

# T dir: outside a project fails with empty stdout.
mkdir -p "$TMP/not-a-project"
if OUT=$(cd "$TMP/not-a-project" && "$T" dir 2>/dev/null); then fail 'T dir succeeded outside a project'; fi
[[ -z "$OUT" ]] || fail "T dir wrote to stdout on failure: $OUT"

# T: help works anywhere.
(cd "$TMP" && "$T" h > /dev/null) || fail 'T h failed outside a project'

printf 'tasks dir tests passed\n'
