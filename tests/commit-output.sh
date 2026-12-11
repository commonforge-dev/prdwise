#!/usr/bin/env bash
# End-to-end contract tests for scripts/Commit. Bash + standard Unix tools only.
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
TODAY=$(date +%Y-%m-%d)
PASS=0
FAIL=0

check() {
    local label=$1
    shift
    if "$@"; then
        PASS=$((PASS + 1))
    else
        printf 'FAIL: %s [%s]\n' "$CASE" "$label" >&2
        FAIL=$((FAIL + 1))
    fi
}

# Every mutating VCS operation is intercepted; unexpected commands fail closed.
mkdir -p "$TMP/bin"
cat > "$TMP/bin/mock" <<'MOCK'
#!/usr/bin/env bash
set -euo pipefail
name=${0##*/}
trap 'rc=$?; if ((rc >= 90)); then printf "%s: unexpected mock invocation (%s)\n" "$name" "$rc" >> "$STATE/mock-errors"; fi' EXIT
case "$name" in
    claude)
        [[ $# == 2 && $1 == -p ]] || exit 90
        case "$2" in
            'Generate a prdwise CHANGELOG'*) kind=changelog ;;
            'Generate an informational'*) kind=hg ;;
            'Summarize'*) kind=git ;;
            'Review'*) kind=review ;;
            *) printf 'Unexpected Claude prompt: %s\n' "$2" >&2; exit 91 ;;
        esac
        printf '%s\n' "$2" > "$STATE/prompt-$kind"
        cat "$STATE/$kind"
        [[ ! -f "$STATE/fail-$kind" ]]
        ;;
    hg)
        case "${1:-}" in
            status) [[ -f "$STATE/clean" ]] || printf 'M feature.md\n' ;;
            diff) printf 'diff --git a/feature.md b/feature.md\n+New behavior\n' ;;
            log) printf '12:abcdef 2026-01-01 Add feature\n' ;;
            commit)
                [[ $# == 3 && $2 == -m ]] || exit 92
                [[ ! -f "$STATE/hg-commit" ]] || exit 93
                printf '%s' "$3" > "$STATE/hg-commit"
                printf 'hg\n' >> "$STATE/order"
                ;;
            *) exit 94 ;;
        esac
        ;;
    git)
        case "${1:-}" in
            log) printf '2026-01-01T00:00:00+00:00\n' ;;
            add)
                [[ $# == 2 && $2 == -A ]] || exit 95
                printf 'add\n' >> "$STATE/order"
                : > "$STATE/git-add"
                ;;
            commit)
                [[ $# == 3 && $2 == -m ]] || exit 96
                [[ ! -f "$STATE/git-commit" ]] || exit 97
                printf '%s' "$3" > "$STATE/git-commit"
                printf 'git\n' >> "$STATE/order"
                ;;
            *) exit 98 ;;
        esac
        ;;
    editor)
        [[ $# == 1 ]] || exit 99
        count=0
        [[ ! -f "$STATE/editor-count" ]] || read -r count < "$STATE/editor-count"
        count=$((count + 1))
        printf '%s\n' "$count" > "$STATE/editor-count"
        cat "$STATE/edit-$count" > "$1"
        ;;
    *) exit 100 ;;
esac
MOCK
for name in claude hg git editor; do
    cp "$TMP/bin/mock" "$TMP/bin/$name"
    chmod +x "$TMP/bin/$name"
done

fixture() {
    CASE=$1
    STATE="$TMP/$CASE"
    mkdir -p "$STATE/work" "$STATE/tmp"
    printf 'Need changelog: yes\nRecommendation: New behavior.\n' > "$STATE/review"
    printf 'Add validated commit output' > "$STATE/hg"
    printf 'Publish validated commit output\n\n- Reject invalid artifacts' > "$STATE/git"
    printf '## %s — Validate output\n\nReject malformed generated artifacts.\n\n- Project-side action: Update the helper.\n' "$TODAY" > "$STATE/changelog"
    printf '# Changelog\n\n## 2020-01-01 — Existing\n\nKeep this entry.\n' > "$STATE/work/CHANGELOG.md"
    cp "$STATE/work/CHANGELOG.md" "$STATE/original"
}

run_commit() {
    printf '%s' "$1" > "$STATE/input"
    RC=0
    (cd "$STATE/work" && env PATH="$TMP/bin:$PATH" STATE="$STATE" \
        TMPDIR="$STATE/tmp" VISUAL=editor EDITOR=editor \
        bash "$ROOT/scripts/Commit" < "$STATE/input" > "$STATE/output" 2>&1) || RC=$?
    check 'mock command protocol respected' test ! -s "$STATE/mock-errors"
}

partial_not_displayed() {
    local first_line
    IFS= read -r first_line < "$STATE/$1" || [[ -n "$first_line" ]]
    ! grep -Fq -- "$first_line" "$STATE/output"
}

no_commits() {
    check 'no Hg commit' test ! -e "$STATE/hg-commit"
    check 'no Git staging' test ! -e "$STATE/git-add"
    check 'no Git commit' test ! -e "$STATE/git-commit"
}

unchanged() {
    check 'changelog unchanged' cmp -s "$STATE/original" "$STATE/work/CHANGELOG.md"
}

# Happy path exercises real insertion, both VCS flows, and multiline messages.
fixture valid
run_commit $'y\na\na\ny\na\n'
check 'successful exit' test "$RC" -eq 0
check 'Hg exact message' cmp -s "$STATE/hg" "$STATE/hg-commit"
check 'Git exact message' cmp -s "$STATE/git" "$STATE/git-commit"
printf 'hg\nadd\ngit\n' > "$STATE/expected-order"
check 'Hg before Git staging and commit' cmp -s "$STATE/expected-order" "$STATE/order"
{
    printf '# Changelog\n\n'
    cat "$STATE/changelog"
    printf '\n'
    printf '## 2020-01-01 — Existing\n\nKeep this entry.\n'
} > "$STATE/expected-changelog"
check 'entry inserted exactly once before existing entries' cmp -s "$STATE/expected-changelog" "$STATE/work/CHANGELOG.md"
for kind in changelog hg git; do
    check "$kind prompt requires only requested output" grep -Eiq 'only|nothing else' "$STATE/prompt-$kind"
    check "$kind prompt excludes surrounding prose" grep -Eiq 'commentary|explanations?|preamble|artifact' "$STATE/prompt-$kind"
done
check 'changelog prompt includes canonical heading' grep -Fq "## $TODAY —" "$STATE/prompt-changelog"

# Accepting invalid generated output must not bypass validation, including Git.
invalid_messages=(
    '' $' \t\n '
    $'```\nAdd feature\n```' $'~~~text\nAdd feature\n~~~'
    $'Add feature\n```' $'Add feature\n~~~'
    'I recommend this commit message: Add feature'
    'Should I commit these changes?'
    'Here is the commit message: Add feature'
    "Here's the commit message: Add feature"
)
for stage in hg git; do
    for i in "${!invalid_messages[@]}"; do
        fixture "invalid-$stage-$i"
        printf '%s' "${invalid_messages[$i]}" > "$STATE/$stage"
        if [[ $stage == git ]]; then
            : > "$STATE/clean"
            run_commit $'y\na\nq\n'
        else
            run_commit $'n\na\nq\n'
        fi
        check 'invalid accept followed by quit fails' test "$RC" -ne 0
        no_commits
        unchanged
    done

done

# Invalid edits must be revalidated; valid edits can recover without restarting.
for stage in hg git changelog; do
    fixture "bad-edit-$stage"
    printf 'Here is the requested artifact:\n```\nnot an artifact\n```\n' > "$STATE/edit-1"
    case "$stage" in
        hg) input=$'n\ne\na\nq\n' ;;
        git) : > "$STATE/clean"; input=$'y\ne\na\nq\n' ;;
        changelog) input=$'y\ne\na\nq\n' ;;
    esac
    run_commit "$input"
    check 'invalid edit cannot be accepted' test "$RC" -ne 0
    no_commits
    unchanged

    fixture "repair-$stage"
    printf 'Should I use this instead?\n' > "$STATE/edit-1"
    cp "$STATE/$stage" "$STATE/edit-2"
    case "$stage" in
        hg) input=$'n\ne\na\ne\na\nn\n' ;;
        git) : > "$STATE/clean"; input=$'y\ne\na\ne\na\n' ;;
        changelog) input=$'y\ne\na\ne\na\na\nn\n' ;;
    esac
    run_commit "$input"
    check 'second valid edit recovers' test "$RC" -eq 0
    check 'both edits were requested' test "$(cat "$STATE/editor-count")" = 2
    if [[ $stage == git ]]; then
        check 'repaired Git message' cmp -s "$STATE/git" "$STATE/git-commit"
    else
        check 'recovered Hg commit' cmp -s "$STATE/hg" "$STATE/hg-commit"
        if [[ $stage == changelog ]]; then
            {
                printf '# Changelog\n\n'
                cat "$STATE/edit-2"
                printf '\n## 2020-01-01 — Existing\n\nKeep this entry.\n'
            } > "$STATE/expected-changelog"
            check 'repaired entry inserted exactly' cmp -s "$STATE/expected-changelog" "$STATE/work/CHANGELOG.md"
        fi
    fi
done

heading="## $TODAY — Validate output"
invalid_changelogs=(
    "$heading"$'\n\nBody without action.'
    "## $TODAY - Validate output"$'\n\nBody.\n\n- Project-side action: Update.'
    "## $TODAY – Validate output"$'\n\nBody.\n\n- Project-side action: Update.'
    $'## 1900-01-01 — Wrong date\n\nBody.\n\n- Project-side action: Update.'
    "### $TODAY — Wrong level"$'\n\nBody.\n\n- Project-side action: Update.'
    "## $TODAY — "$'\n\nBody.\n\n- Project-side action: Update.'
    "$heading"$'\n\n- Project-side action: Update.'
    "$heading"$'\n\nBody.\n\n- Project-side action:   '
    "$heading"$'\n\nBody.\n\n- Project-side action: Update.\n- Project-side action: Again.'
    "$heading"$'\n\nBody.\n\n- Project-side action: Update.\nMore text.'
    $'```markdown\n'"$heading"$'\n\nBody.\n\n- Project-side action: Update.\n```'
    $'~~~\n'"$heading"$'\n\nBody.\n\n- Project-side action: Update.\n~~~'
    $'Here is the changelog:\n'"$heading"$'\n\nBody.\n\n- Project-side action: Update.'
    "$heading"$'\n\nI recommend adding this entry.\n\n- Project-side action: Update.'
)
for i in "${!invalid_changelogs[@]}"; do
    fixture "invalid-changelog-$i"
    printf '%s' "${invalid_changelogs[$i]}" > "$STATE/changelog"
    run_commit $'y\na\nq\n'
    check 'invalid changelog cannot be accepted' test "$RC" -ne 0
    no_commits
    unchanged
done

# EOF at every prompt and quit at every confirmation are failures, not success.
for point in advice changelog hg git-choice git; do
    fixture "eof-$point"
    case "$point" in
        advice) input='' ;;
        changelog) input=$'y\n' ;;
        hg) input=$'n\n' ;;
        git-choice) : > "$STATE/clean"; input='' ;;
        git) : > "$STATE/clean"; input=$'y\n' ;;
    esac
    run_commit "$input"
    check 'EOF exits nonzero' test "$RC" -ne 0
    no_commits
    unchanged
done
for stage in changelog hg git; do
    for quit in q Q; do
        fixture "quit-$stage-$quit"
        case "$stage" in
            changelog) input=$'y\n' ;;
            hg) input=$'n\n' ;;
            git) : > "$STATE/clean"; input=$'y\n' ;;
        esac
        run_commit "$input$quit"$'\n'
        check 'quit exits nonzero' test "$RC" -ne 0
        no_commits
        unchanged
    done
done

# Valid-looking partial stdout from a failing Claude must never be accepted.
for stage in changelog hg git; do
    fixture "claude-failure-$stage"
    : > "$STATE/fail-$stage"
    case "$stage" in
        changelog) input=$'y\na\nq\n' ;;
        hg) input=$'n\na\nq\n' ;;
        git) : > "$STATE/clean"; input=$'y\na\nq\n' ;;
    esac
    run_commit "$input"
    check 'failed generation cannot be accepted' test "$RC" -ne 0
    no_commits
    unchanged
    # Compare the literal artifact, not generic text that may occur in warnings.
    check 'partial artifact absent from display' partial_not_displayed "$stage"
done
fixture review-failure
: > "$STATE/fail-review"
run_commit $'n\na\nn\n'
check 'advice failure still permits manual choice' test "$RC" -eq 0
check 'manual choice commits valid message' cmp -s "$STATE/hg" "$STATE/hg-commit"
unchanged

# Both generated and editor-supplied artifacts must retain literal backslashes.
for source in generated edited; do
    fixture "backslashes-$source"
    printf '%s' 'Preserve C:\new\tools and literal \n, \t, \\ paths' > "$STATE/hg"
    cp "$STATE/hg" "$STATE/git"
    printf '## %s — Preserve paths\n\n%s\n\n%s\n' "$TODAY" \
        'Keep C:\new\tools and literal \n, \t, \\ intact.' \
        '- Project-side action: Copy C:\new\tools without expanding \n.' > "$STATE/changelog"
    if [[ $source == edited ]]; then
        cp "$STATE/changelog" "$STATE/edit-1"
        cp "$STATE/hg" "$STATE/edit-2"
        cp "$STATE/git" "$STATE/edit-3"
        input=$'y\ne\na\ne\na\ny\ne\na\n'
    else
        input=$'y\na\na\ny\na\n'
    fi
    run_commit "$input"
    check 'backslash flow succeeds' test "$RC" -eq 0
    check 'Hg preserves backslashes' cmp -s "$STATE/hg" "$STATE/hg-commit"
    check 'Git preserves backslashes' cmp -s "$STATE/git" "$STATE/git-commit"
    {
        printf '# Changelog\n\n'
        cat "$STATE/changelog"
        printf '\n## 2020-01-01 — Existing\n\nKeep this entry.\n'
    } > "$STATE/expected-changelog"
    check 'inserted changelog preserves literal bytes' cmp -s "$STATE/expected-changelog" "$STATE/work/CHANGELOG.md"
done

printf 'commit output tests: %s passed, %s failed\n' "$PASS" "$FAIL"
[[ $FAIL -eq 0 ]]
