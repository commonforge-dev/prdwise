#!/usr/bin/env bash
# Verify canonical task dependency fields and T execution-order parsing.

set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

fail() {
    printf 'FAIL: %s\n' "$1" >&2
    exit 1
}

expect_eq() {
    local expected=$1
    local actual=$2
    local message=$3
    [[ "$actual" == "$expected" ]] || fail "$message\nexpected: $expected\nactual: $actual"
}

expect_match() {
    local pattern=$1
    local value=$2
    local message=$3
    [[ "$value" =~ $pattern ]] || fail "$message\nvalue: $value"
}

expect_not_match() {
    local pattern=$1
    local value=$2
    local message=$3
    [[ ! "$value" =~ $pattern ]] || fail "$message\nvalue: $value"
}

phase_for_task() {
    local task_id=$1
    awk -v task_id="$task_id" '
        /^Phase [0-9]+/ { phase = $2 }
        $1 == task_id { print phase; exit }
    '
}

dependency_notes_follow() {
    awk '
        BEGIN { result = 1 }
        /^[[:space:]]*\*\*Dependencies\*\*:/ { dependencies = 1; next }
        dependencies && /^[[:space:]]*$/ { next }
        dependencies {
            if ($0 ~ /^[[:space:]]*\*\*Dependency notes\*\*:/) result = 0
            exit
        }
        END { exit result }
    '
}

expect_rejected_dependency() {
    local case_name=$1
    local field=$2
    local expected_error=$3
    local project="$TMP/$case_name"
    local output

    mkdir -p "$project/tasks/details"
    cat > "$project/tasks/index.md" <<'EOF'
# Active Tasks

- [ ] a10 invalid dependency fixture
EOF
    cat > "$project/tasks/details/a10.md" <<EOF
# a10: Invalid dependency fixture

$field
EOF

    if output=$(cd "$project" && bash "$ROOT/scripts/T" o 2>&1); then
        fail "$case_name should fail dependency validation"
    fi
    expect_match "$expected_error" "$output" "$case_name should report the validation error"
}

canonical_fields=(
    agent-task-rules.md
    create-task.md
    generate-tasks.md
    learn-technical.md
    learn-writing.md
    profiles/technical/task-fields.md
    profiles/writing/task-fields.md
    profiles/business/task-fields.md
)

for file in "${canonical_fields[@]}"; do
    grep -Fq '**Dependencies**: None | <bare-task-id> [<bare-task-id> ...]' "$ROOT/$file" || fail "$file lacks canonical Dependencies shape"
    grep -Fq '**Dependency notes**:' "$ROOT/$file" || fail "$file lacks Dependency notes"
    dependency_notes_follow < "$ROOT/$file" || fail "$file does not place Dependency notes immediately after Dependencies"
done

task_templates=(create-task.md generate-tasks.md learn-technical.md learn-writing.md agent-task-rules.md)
for file in "${task_templates[@]}"; do
    grep -Fq '**Done when**:' "$ROOT/$file" || fail "$file lacks Done when heading"
done
if grep -R -q --include='*.md' '^[[:space:]]*\*\*Deps\*\*:' "$ROOT"; then
    fail 'framework still contains a **Deps**: field'
fi
grep -Fq "lists that task's ID" "$ROOT/task-checklist.md" || fail 'task-checklist.md lacks dependency validation guidance'
grep -Fq 'task-checklist.md' "$ROOT/create-task.md" || fail 'create-task.md does not check against task-checklist.md'
grep -Fq 'task-checklist.md' "$ROOT/generate-tasks.md" || fail 'generate-tasks.md does not check against task-checklist.md'

mkdir -p "$TMP/tasks/details" "$TMP/tasks/archives/202607"
cat > "$TMP/tasks/index.md" <<'EOF'
# Active Tasks

- [ ] a10 first
- [ ] b10 second
- [ ] c10 third
- [ ] d10 completed and archived dependencies
- [x] y5 completed
EOF

cat > "$TMP/tasks/details/a10.md" <<'EOF'
# a10: First

**Dependencies**: None
EOF

cat > "$TMP/tasks/details/b10.md" <<'EOF'
# b10: Second

**Dependencies**: a10

**Dependency notes**:
- `a10`: Provides the shared contract.
- External prerequisite: Credentials for the c10 environment are available.
EOF

cat > "$TMP/tasks/details/c10.md" <<'EOF'
# c10: Third

**Dependencies**: a10 b10

**Dependency notes**:
- `a10`: Provides the base schema.
- `b10`: Adds the consuming API.
- External prerequisite: Credentials are available.
EOF

cat > "$TMP/tasks/details/d10.md" <<'EOF'
# d10: Completed and archived dependencies

**Dependencies**: x5 y5
EOF

cat > "$TMP/tasks/archives/202607/x5.md" <<'EOF'
# x5: Archived dependency
EOF

output=$(cd "$TMP" && bash "$ROOT/scripts/T" o)
plain_output=$(sed $'s/\033\[[0-9;]*m//g' <<< "$output")
expect_eq '1' "$(phase_for_task a10 <<< "$plain_output")" 'T should schedule a10 in phase 1'
expect_eq '1' "$(phase_for_task d10 <<< "$plain_output")" 'T should resolve completed and archived dependencies'
expect_eq '2' "$(phase_for_task b10 <<< "$plain_output")" 'T should schedule b10 after a10'
expect_eq '3' "$(phase_for_task c10 <<< "$plain_output")" 'T should schedule c10 after both dependencies'
expect_not_match 'External prerequisite|Credentials' "$plain_output" 'T should not parse or display Dependency notes'

expect_rejected_dependency unknown-id '**Dependencies**: z10' 'unknown dependency: z10'
expect_rejected_dependency punctuation '**Dependencies**: a10,' 'invalid \*\*Dependencies\*\*'
expect_rejected_dependency mixed-none '**Dependencies**: None a10' 'invalid \*\*Dependencies\*\*'
expect_rejected_dependency missing-field '**Context**: No dependency field.' 'exactly one \*\*Dependencies\*\*'

printf 'task dependency format tests passed\n'
