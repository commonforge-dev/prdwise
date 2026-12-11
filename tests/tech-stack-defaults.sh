#!/usr/bin/env bash
# Verify setup picks docs/tech-stack.md per profile: defaults/<profile>/ first,
# else profile template.

set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

fail() {
    printf 'FAIL: %s\n' "$1" >&2
    exit 1
}

expect_same() { cmp -s "$1" "$2" || fail "$3: $1 differs from $2"; }
expect_match() { [[ "$2" == *"$1"* ]] || fail "$3"$'\n'"output: $2"; }

export HOME="$TMP/home"
export EDITOR=true VISUAL=true
mkdir -p "$HOME"

PROFILES=(technical writing business)

# Answers per profile up to the tasks-location question, then tasks/ default,
# AGENTS.md, and three editor prompts declined.
answers() {
    case "$1" in
        technical) printf '1\nn\n1\nn\nn\n3\n' ;;
        writing) printf '2\n1\nn\nn\n' ;;
        business) printf '3\n1\nn\n' ;;
    esac
    printf '1\n4\nn\nn\nn\n'
}

# Fresh framework copy with an empty defaults/.
new_fw() {
    local fw="$TMP/fw-$1"
    mkdir -p "$fw/defaults"
    cp -r "$ROOT/setup.sh" "$ROOT/templates" "$ROOT/profiles" "$fw/"
    printf '%s\n' "$fw"
}

run_setup() {   # <profile> <framework dir> <project dir>
    mkdir -p "$3"
    answers "$1" | (cd "$3" && bash "$2/setup.sh") 2>&1
}

for p in "${PROFILES[@]}"; do
    [[ -f "$ROOT/profiles/$p/tech-stack-template.md" ]] || fail "missing profiles/$p/tech-stack-template.md"
done
for p in writing business; do
    grep -Eq 'Backend|Frontend|ORM|Migrations' "$ROOT/profiles/$p/tech-stack-template.md" \
        && fail "profiles/$p/tech-stack-template.md has software sections"
done
grep -Fq 'docs/article-style-guide.md' "$ROOT/profiles/writing/tech-stack-template.md" \
    || fail 'writing template does not reference docs/article-style-guide.md'

# No defaults: profile template.
FW=$(new_fw none)
for p in "${PROFILES[@]}"; do
    P="$TMP/none-$p"
    OUT=$(run_setup "$p" "$FW" "$P")
    expect_same "$P/docs/tech-stack.md" "$FW/profiles/$p/tech-stack-template.md" "no defaults, $p"
    expect_match "from profiles/$p/tech-stack-template.md" "$OUT" "no defaults, $p: wrong source reported"
    grep -Eq '^\[[a-z,]+\] ' "$P/AGENTS.md" && fail "$p: profile tag left in AGENTS.md"
    case "$p" in
        technical) want='Before writing implementation code' ;;
        writing) want='Before drafting anything to be published' ;;
        business) want='Before producing a deliverable' ;;
    esac
    [[ $(grep -c '^Before ' "$P/AGENTS.md") == 1 ]] || fail "$p: expected one Task First line"
    grep -Fq "$want" "$P/AGENTS.md" || fail "$p: wrong Task First"
done

# Per-profile defaults: used for their own profile only.
FW=$(new_fw per)
for p in "${PROFILES[@]}"; do
    mkdir -p "$FW/defaults/$p"
    printf '# %s default\n' "$p" > "$FW/defaults/$p/tech-stack.md"
done
for p in "${PROFILES[@]}"; do
    P="$TMP/per-$p"
    OUT=$(run_setup "$p" "$FW" "$P")
    expect_same "$P/docs/tech-stack.md" "$FW/defaults/$p/tech-stack.md" "per-profile default, $p"
    expect_match "from defaults/$p/tech-stack.md" "$OUT" "per-profile default, $p: wrong source reported"
done

# Existing docs/tech-stack.md is kept.
P="$TMP/existing-business"
mkdir -p "$P/docs"
printf '# Mine\n' > "$P/docs/tech-stack.md"
OUT=$(run_setup business "$FW" "$P")
grep -Fqx '# Mine' "$P/docs/tech-stack.md" || fail 'existing docs/tech-stack.md was overwritten'
expect_match 'docs/tech-stack.md already exists, skipping' "$OUT" 'existing docs/tech-stack.md: no skip notice'

printf 'PASS: tech-stack defaults\n'
