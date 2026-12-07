#!/usr/bin/env bash
# prdwise setup script - initializes task management in a project

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

info() { echo -e "${GREEN}==>${NC} $1"; }
warn() { echo -e "${YELLOW}==>${NC} $1"; }
error() { echo -e "${RED}Error:${NC} $1"; exit 1; }

# Visually separate each setup question so answers to the previous one are not
# mistaken for context belonging to the next.
STEP=0
section() {
    STEP=$((STEP + 1))
    echo ""
    echo -e "${CYAN}──────────────────────────────────────────────────────────────${NC}"
    echo -e "${CYAN}${BOLD}  $STEP. $1${NC}"
    echo -e "${CYAN}──────────────────────────────────────────────────────────────${NC}"
    echo ""
}

validate_agent_template() {
    local template_file="$1"
    local missing=()

    grep -q '\[PATH\]' "$template_file" 2>/dev/null || missing+=("[PATH]")
    grep -q '\[PROFILE\]' "$template_file" 2>/dev/null || missing+=("[PROFILE]")
    grep -q '\[LEARNING_MODE_BLOCK\]' "$template_file" 2>/dev/null || missing+=("[LEARNING_MODE_BLOCK]")
    grep -q '\[CONTEXT7_BLOCK\]' "$template_file" 2>/dev/null || missing+=("[CONTEXT7_BLOCK]")
    grep -q '\[COMMENT_STYLE_BLOCK\]' "$template_file" 2>/dev/null || missing+=("[COMMENT_STYLE_BLOCK]")
    grep -qx '\[TECHNICAL_PREP_BLOCK\]' "$template_file" 2>/dev/null || missing+=("[TECHNICAL_PREP_BLOCK] (own line)")
    grep -q '^Tasks dir: ' "$template_file" 2>/dev/null || missing+=("Tasks dir: line")

    if [[ ${#missing[@]} -gt 0 ]]; then
        error "$template_file is missing required placeholders: ${missing[*]} (see templates/AGENT-INSTRUCTIONS-template.md)"
    fi
}

# Detect prdwise location from script's own directory
PRDWISE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PRDWISE_PATH="${PRDWISE_DIR/#$HOME/\~}"

if [[ -f "$PRDWISE_DIR/defaults/AGENT-INSTRUCTIONS.md" ]]; then
    AGENT_TEMPLATE_SOURCE="$PRDWISE_DIR/defaults/AGENT-INSTRUCTIONS.md"
else
    AGENT_TEMPLATE_SOURCE="$PRDWISE_DIR/templates/AGENT-INSTRUCTIONS-template.md"
fi

info "Found prdwise at: $PRDWISE_DIR"

# Check we're in a project directory (not inside prdwise itself)
if [[ "$(pwd)" == "$PRDWISE_DIR" ]] || [[ "$(pwd)" == "$(realpath "$PRDWISE_DIR")" ]]; then
    error "Run this script from your project directory, not from prdwise itself"
fi

# Additional check: detect if we're inside prdwise by looking for its signature files
if [[ -f "agent-task-rules.md" ]] && [[ -f "task-management-guide.md" ]]; then
    error "You appear to be inside the prdwise directory. Run this script from your project directory instead."
fi

# Validate required placeholders before asking setup questions
validate_agent_template "$AGENT_TEMPLATE_SOURCE"

# Select project profile
section "Project type"
echo "Sets which task categories, PRD sections, and task fields this project uses."
echo ""
echo "  1) Technical  (software, APIs, infrastructure)"
echo "  2) Writing    (articles, content, documentation)"
echo "  3) Business   (operations, marketing, processes)"
echo ""
read -rp "Select [1-3]: "

case $REPLY in
    1) PROFILE="technical" ;;
    2) PROFILE="writing" ;;
    3) PROFILE="business" ;;
    *) PROFILE="technical" ;;
esac

info "Using profile: $PROFILE"

IMPLEMENTATION_READINESS=off
READINESS_LIMITS=""
if [[ "$PROFILE" == "technical" ]]; then
    section "Implementation-readiness packets"
    echo "\"Prep task: <id>\" is how you tell the agent to get a task ready before"
    echo "anyone implements it. Today that means: review the task's architecture,"
    echo "research the codebase, and rate how hard the task is."
    echo ""
    echo "Turning this on adds one more step to that command. The agent writes a"
    echo "readiness packet into the task file recording which files it expects to"
    echo "change, what it checked for existing callers, what it will test, and"
    echo "what you should verify by hand before calling the task done."
    echo ""
    echo "Worth it when tasks are risky or you review work you did not write."
    echo "The cost is that prep takes longer and task files get noticeably longer."
    echo ""
    echo "  y) On"
    echo "  N) Off - prep works exactly as it does today (default)"
    echo ""
    read -rp "Select [y/N]: "
    [[ $REPLY =~ ^[Yy]$ ]] && IMPLEMENTATION_READINESS=required

    if [[ "$IMPLEMENTATION_READINESS" == required ]]; then
        section "Task-size limits"
        echo "Agents get unreliable on tasks that sprawl - many files changed at once,"
        echo "or many separate behaviors to keep correct. While prepping, the agent"
        echo "counts both and can tell you when a task has grown past the point where"
        echo "it is likely to be implemented well in one pass."
        echo ""
        echo "It triggers above 6 production/config/test files or 6 separately"
        echo "testable behaviors. You can change either number later."
        echo ""
        echo "Whichever you pick, a task with an unresolved design decision is always"
        echo "stopped. This setting only controls what happens to oversized tasks."
        echo ""
        echo "  1) Advisory  - warn you and suggest how to split it, but finish prep"
        echo "                 and leave the task ready to implement (default)"
        echo "  2) Blocking  - stop prep. You split the task, or write an approved"
        echo "                 exception into it, before implementation starts"
        echo "  3) Off       - never check task size"
        echo ""
        echo "Edit the \"Readiness limits\" line in your agent instructions later to"
        echo "change the mode or the two numbers. Writing \"6 production files\""
        echo "instead of \"6 files\" there stops test files counting toward the"
        echo "budget, which suits a project where each production file drags its"
        echo "own test file along."
        echo ""
        read -rp "Select [1-3]: "

        case $REPLY in
            2) READINESS_LIMITS="6 files, 6 behaviors, blocking" ;;
            3) READINESS_LIMITS="none" ;;
            *) READINESS_LIMITS="6 files, 6 behaviors, advisory" ;;
        esac
    fi
fi

# Ask about terse output style
section "Agent output style"
echo "How much prose the agent writes back to you in chat. Does not affect the"
echo "code or documents it produces."
echo ""
echo "  1) Standard    (readable, recommended for teams)"
echo "  2) Compressed  (token-efficient, terse output). Based on caveman compression style - https://github.com/wilpel/caveman-compression"
echo ""
read -rp "Select [1-2]: "

case $REPLY in
    2) ENABLE_CAVEMAN=true ;;
    *) ENABLE_CAVEMAN=false ;;
esac

# Ask about ADR support
section "Architecture Decision Records (ADRs)"
echo "An ADR is a short file recording one architectural decision: what you chose,"
echo "what you rejected, and why. Months later it answers \"why is it built this"
echo "way?\" without digging through history."
echo ""
echo "Enabling creates an adrs/ directory and tells the agent to offer writing one"
echo "after a task that involved a significant technical choice. It only offers -"
echo "nothing is recorded without your say-so."
echo ""
echo "Skip this for small or short-lived projects."
echo ""
read -rp "Enable ADRs? [y/N] "
ENABLE_ADRS=false
[[ $REPLY =~ ^[Yy]$ ]] && ENABLE_ADRS=true

# Ask about Context7
section "Context7"
echo "Context7 is an optional MCP server that fetches current documentation for"
echo "libraries and frameworks, so the agent looks up real API details instead of"
echo "relying on what it happens to remember. Useful when you work with fast-"
echo "moving dependencies."
echo ""
echo "This question installs nothing. It only records in your agent instructions"
echo "that Context7 is available, so the agent knows it may use it."
echo ""
echo "Answer yes only if you have already installed it. If unsure, answer no -"
echo "you can add the note later."
echo ""
read -rp "Is Context7 already installed? [y/N] "
ENABLE_CONTEXT7=false
[[ $REPLY =~ ^[Yy]$ ]] && ENABLE_CONTEXT7=true

# Ask about learning mode
ENABLE_LEARNING_MODE=false
COACHING_STYLE=""

case "$PROFILE" in
    technical)
        section "Learning mode"
        echo "Learning mode is for new technical projects where you want coaching instead of direct implementation."
        echo ""
        echo "Normal mode: the agent can plan and implement work for you."
        echo "Learning mode: the agent does not write task-specific code, keeps tasks broad, and helps through questions, hints, reviews, and generic examples."
        echo "Learning mode is a setup-time choice for new projects, not something to turn on for an existing codebase."
        echo "If you later want normal implementation help, you must manually remove the learning-mode block from the agent file."
        echo ""
        echo "See $PRDWISE_PATH/docs/enable-learning-mode.md for details."
        echo ""
        read -rp "Enable learning mode? [y/N] "
        COACHING_STYLE="guided-practice"
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            ENABLE_LEARNING_MODE=true

            section "Coaching style"
            echo "This changes how the agent teaches, not whether learning mode is on:"
            echo ""
            echo "  1) Strict coach    - full-lifecycle: Socratic before code, helps during, reviews after"
            echo "  2) Guided practice - default; skips Socratic phase. Nudges, debugging, docs during implementation"
            echo "  3) Reviewer mode   - post-code review only; you implement first, agent reviews after"
            echo ""
            echo "If unsure, pick guided practice."
            echo ""
            read -rp "Select [1-3]: "

            case $REPLY in
                1) COACHING_STYLE="strict-coach" ;;
                3) COACHING_STYLE="reviewer-mode" ;;
                *) COACHING_STYLE="guided-practice" ;;
            esac
        fi
        ;;
    writing)
        section "Learning mode"
        echo "Learning mode is for new writing projects where you want coaching instead of direct drafting."
        echo ""
        echo "Normal mode: the agent can help plan and write deliverables for you."
        echo "Learning mode: the agent does not write the piece for you. It coaches your decisions or reviews your draft without taking over the work."
        echo "Learning mode is a setup-time choice for new projects, not something to turn on for an existing project."
        echo "If you later want normal writing help, you must manually remove the learning-mode block from the agent file."
        echo ""
        echo "See $PRDWISE_PATH/docs/enable-learning-mode.md for details."
        echo ""
        read -rp "Enable learning mode? [y/N] "
        COACHING_STYLE="strict-coach"
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            ENABLE_LEARNING_MODE=true

            section "Coaching style"
            echo "This changes how the agent guides the writing, not whether learning mode is on:"
            echo ""
            echo "  1) Strict coach - full-lifecycle: pre-draft Socratic questions, plus review of drafts after"
            echo "  2) Editor       - post-draft review only; skip the planning, just review what you bring"
            echo ""
            echo "If unsure, pick strict coach."
            echo ""
            read -rp "Select [1-2]: "

            case $REPLY in
                2) COACHING_STYLE="editor" ;;
                *) COACHING_STYLE="strict-coach" ;;
            esac
        fi
        ;;
    business)
        section "Learning mode"
        echo "Learning mode is not offered for business projects. Use the standard mode for operations, marketing, and process work."
        ;;
esac

# Ask about code comment verbosity (technical profile only)
COMMENT_STYLE="standard"
if [[ "$PROFILE" == "technical" ]]; then
    section "Code comment verbosity"
    echo "How heavily the agent comments the code it writes."
    echo "Every level: a comment finding alone never fails a code review."
    echo ""
    echo "  1) None         (no comments by default, not even on public symbols; strictest)"
    echo "  2) Minimal      (comment only non-obvious 'why'; no requirement numbers in code)"
    echo "  3) Standard     (public-API doc comments + 'why' comments; recommended)"
    echo "  4) Explanatory  (document all public symbols + explain non-trivial logic; teaching)"
    echo ""
    read -rp "Select [1-4]: "

    case $REPLY in
        1) COMMENT_STYLE="none" ;;
        2) COMMENT_STYLE="minimal" ;;
        4) COMMENT_STYLE="explanatory" ;;
        *) COMMENT_STYLE="standard" ;;
    esac
    info "Using code comment style: $COMMENT_STYLE"
fi

# Ask where task files live
section "Task files location"
echo "Where should task files live?"
echo ""
echo "  1) tasks/ inside this project (default)"
echo "     + Anyone who gets the project gets its tasks."
echo "     + Nothing to configure; works wherever the project folder lives."
echo "     - Every task change (status, new task, edit, archive) is also a change"
echo "       to the project and mixes with the project's own changes."
echo ""
echo "  2) A separate folder (absolute path)"
echo "     + When the folder is outside the project, task changes never touch"
echo "       the project."
echo "     - Anyone else working on the project needs both folders, and must set"
echo "       the path to their own copy of the tasks folder."
echo "     - The path is tied to this machine; moving the tasks folder means"
echo "       editing the setting by hand."
echo "     - The project folder alone no longer shows planned or done work."
echo ""
read -rp "Select [1-2]: "

TASKS_SETTING="tasks/"
TASKS_ROOT="tasks"
if [[ $REPLY == "2" ]]; then
    while true; do
        read -rp "Absolute path for task files: " TASKS_INPUT
        case "$TASKS_INPUT" in
            "~") TASKS_INPUT="$HOME" ;;
            "~/"*) TASKS_INPUT="$HOME/${TASKS_INPUT#\~/}" ;;
        esac
        while [[ "$TASKS_INPUT" == */ && "$TASKS_INPUT" != "/" ]]; do
            TASKS_INPUT="${TASKS_INPUT%/}"
        done
        if [[ -z "$TASKS_INPUT" ]]; then
            warn "Path is empty"
        elif [[ "$TASKS_INPUT" != /* ]]; then
            warn "Path must be absolute (start with / or ~/)"
        elif [[ ! "$TASKS_INPUT" =~ ^/[A-Za-z0-9._/-]+$ ]]; then
            warn "Path may contain only letters, digits, and . _ - /"
        else
            # Nearest existing ancestor decides whether mkdir -p can succeed.
            TASKS_PROBE="$TASKS_INPUT"
            while [[ ! -e "$TASKS_PROBE" ]]; do
                TASKS_PROBE="$(dirname "$TASKS_PROBE")"
            done
            if [[ ! -d "$TASKS_PROBE" ]]; then
                warn "$TASKS_PROBE exists and is not a directory"
            elif [[ ! -w "$TASKS_PROBE" || ! -x "$TASKS_PROBE" ]]; then
                warn "$TASKS_PROBE is not writable"
            else
                break
            fi
        fi
    done
    TASKS_SETTING="$TASKS_INPUT"
    TASKS_ROOT="$TASKS_INPUT"
    PROJECT_REAL="$(pwd -P)"
    TASKS_REAL="$(realpath -m "$TASKS_ROOT" 2>/dev/null || echo "$TASKS_ROOT")"
    if [[ "$TASKS_REAL" == "$PROJECT_REAL" || "$TASKS_REAL" == "$PROJECT_REAL"/* ]]; then
        warn "$TASKS_ROOT is inside this project: task changes will still change the project"
    fi
fi
info "Using tasks dir: $TASKS_SETTING"

# Create directory structure
info "Creating directory structure..."

mkdir -p "$TASKS_ROOT/details" "$TASKS_ROOT/backlog" "$TASKS_ROOT/cancelled" "$TASKS_ROOT/archives"
mkdir -p specs
mkdir -p docs
if [[ "$ENABLE_ADRS" == true ]]; then
    mkdir -p adrs
fi

# Create index.md from profile
if [[ ! -f "$TASKS_ROOT/index.md" ]]; then
    cp "$PRDWISE_DIR/profiles/$PROFILE/index-sections.md" "$TASKS_ROOT/index.md"
    info "Created $TASKS_ROOT/index.md"
else
    warn "$TASKS_ROOT/index.md already exists, skipping"
fi

# Create next-ids.md from profile
if [[ ! -f "$TASKS_ROOT/next-ids.md" ]]; then
    cp "$PRDWISE_DIR/profiles/$PROFILE/next-ids.md" "$TASKS_ROOT/next-ids.md"
    info "Created $TASKS_ROOT/next-ids.md"
else
    warn "$TASKS_ROOT/next-ids.md already exists, skipping"
fi

# Create backlog/index.md
if [[ ! -f "$TASKS_ROOT/backlog/index.md" ]]; then
    cat > "$TASKS_ROOT/backlog/index.md" << 'EOF'
# Backlog

Ideas and future work not yet scheduled.
EOF
    info "Created $TASKS_ROOT/backlog/index.md"
else
    warn "$TASKS_ROOT/backlog/index.md already exists, skipping"
fi

# Detect existing agent instructions file or ask user to choose
detect_agent_file() {
    for f in CLAUDE.md AGENTS.md .cursorrules .windsurfrules; do
        if [[ -f "$f" ]]; then
            echo "$f"
            return
        fi
    done
    echo ""
}

EXISTING_AGENT_FILE=$(detect_agent_file)

if [[ -z "$EXISTING_AGENT_FILE" ]]; then
    section "Agent instructions file"
    echo "Everything chosen above is written into one file your AI editor reads"
    echo "automatically. Pick the one your editor looks for."
    echo ""
    echo "  1) Claude Code  (CLAUDE.md)"
    echo "  2) Cursor       (.cursorrules)"
    echo "  3) Windsurf     (.windsurfrules)"
    echo "  4) Other/Generic (AGENTS.md)"
    echo ""
    read -rp "Select [1-4]: "

    case $REPLY in
        1) AGENT_FILE="CLAUDE.md" ;;
        2) AGENT_FILE=".cursorrules" ;;
        3) AGENT_FILE=".windsurfrules" ;;
        4) AGENT_FILE="AGENTS.md" ;;
        *) AGENT_FILE="CLAUDE.md" ;;
    esac
else
    AGENT_FILE="$EXISTING_AGENT_FILE"
    section "Agent instructions file"
    echo "Found existing $AGENT_FILE, so setup will not ask which file to create and"
    echo "will not overwrite it. The new instructions go to $AGENT_FILE.new; merge what"
    echo "you want into $AGENT_FILE yourself, then delete $AGENT_FILE.new."
fi

# Determine output path — write to .new if file already exists
if [[ -n "$EXISTING_AGENT_FILE" ]]; then
    OUTPUT_FILE="${AGENT_FILE}.new"
else
    OUTPUT_FILE="$AGENT_FILE"
fi

cp "$AGENT_TEMPLATE_SOURCE" "$OUTPUT_FILE"

# Replace Technical Prep before path/profile substitution
if [[ "$PROFILE" == "technical" ]]; then
    TECHNICAL_PREP_BLOCK=$'## Technical Prep\n\n**Implementation readiness packets**: '
    TECHNICAL_PREP_BLOCK+="$IMPLEMENTATION_READINESS"
    [[ -n "$READINESS_LIMITS" ]] && TECHNICAL_PREP_BLOCK+=$'\n**Readiness limits**: '"$READINESS_LIMITS"

    sed -i.bak \
        -e '/^\[TECHNICAL_PREP_BLOCK\]$/r /dev/stdin' \
        -e '/^\[TECHNICAL_PREP_BLOCK\]$/d' \
        "$OUTPUT_FILE" <<<"$TECHNICAL_PREP_BLOCK" && rm -f "${OUTPUT_FILE}.bak"
else
    sed -i.bak "/^\[TECHNICAL_PREP_BLOCK\]$/d" "$OUTPUT_FILE" && rm -f "${OUTPUT_FILE}.bak"
fi

# Replace learning mode placeholder before path substitution
if grep -q "\[LEARNING_MODE_BLOCK\]" "$OUTPUT_FILE" 2>/dev/null; then
    if [[ "$ENABLE_LEARNING_MODE" == true ]]; then
        case "$PROFILE" in
            writing)
                LEARN_FILE="learn-writing.md"
                LEARN_VERB="writing help"
                ;;
            *)
                LEARN_FILE="learn-technical.md"
                LEARN_VERB="implementation help"
                ;;
        esac
        LEARNING_MODE_BLOCK=$'## Learning Mode\n\nRead `[PATH]/'"$LEARN_FILE"$'` before creating PRDs, creating tasks, generating tasks, or giving '"$LEARN_VERB"$'.\n\nScope: new projects only\nCoaching style: '
        LEARNING_MODE_BLOCK+="$COACHING_STYLE"

        sed -i.bak \
            -e '/^\[LEARNING_MODE_BLOCK\]$/r /dev/stdin' \
            -e '/^\[LEARNING_MODE_BLOCK\]$/d' \
            "$OUTPUT_FILE" <<<"$LEARNING_MODE_BLOCK" && rm -f "${OUTPUT_FILE}.bak"
    else
        sed -i.bak "/^\[LEARNING_MODE_BLOCK\]$/d" "$OUTPUT_FILE" && rm -f "${OUTPUT_FILE}.bak"
    fi
fi

# Replace Context7 placeholder before path substitution
if grep -q "\[CONTEXT7_BLOCK\]" "$OUTPUT_FILE" 2>/dev/null; then
    if [[ "$ENABLE_CONTEXT7" == true ]]; then
        CONTEXT7_BLOCK=$'## Documentation Tools\n\nContext7 is installed. Use it for current library, framework, API, and tooling docs when accuracy matters.'

        sed -i.bak \
            -e '/^\[CONTEXT7_BLOCK\]$/r /dev/stdin' \
            -e '/^\[CONTEXT7_BLOCK\]$/d' \
            "$OUTPUT_FILE" <<<"$CONTEXT7_BLOCK" && rm -f "${OUTPUT_FILE}.bak"
    else
        sed -i.bak "/^\[CONTEXT7_BLOCK\]$/d" "$OUTPUT_FILE" && rm -f "${OUTPUT_FILE}.bak"
    fi
fi

# Replace code comment style placeholder (technical profile only; other profiles
# produce no code, so the block is removed)
if grep -q "\[COMMENT_STYLE_BLOCK\]" "$OUTPUT_FILE" 2>/dev/null; then
    if [[ "$PROFILE" == "technical" ]]; then
        case "$COMMENT_STYLE" in
            none)
                COMMENT_STYLE_BLOCK=$'## Code Comments\n\nWrite no code comments by default, including on exported or public symbols. A symbol is not owed a doc comment because it is public.\n\nA non-directive comment is allowed only when a capable reader, after inspecting the surrounding code, types, callers, and tests, could not otherwise reliably infer a necessary constraint, invariant, reason, or workaround \xe2\x80\x94 and then only the minimum wording that resolves it, normally one sentence. When it is unclear whether the fact is inferable, the comment is not justified.\n\nDo not comment to describe what the code does, restate names or types, narrate control flow, summarize tests, preserve task history, or satisfy a documentation convention. Do not cite PRD requirement numbers or reference internal tasks, ADRs, or specs in source code; traceability lives in the commit message and task file. Delete an existing comment unless it passes the same test.\n\nA package or module doc comment attached to the declaration is published interface: keep it, but reduce it to a plain statement of what the unit is for rather than deleting it.'
                ;;
            minimal)
                COMMENT_STYLE_BLOCK=$'## Code Comments\n\nWrite comments only when the *why* is non-obvious \xe2\x80\x94 a hidden constraint, a subtle invariant, a workaround for a specific bug, or behavior that would surprise a reader. Do not write comments that restate what the code does; well-named identifiers cover that. Keep any required file-top description to one line. A public symbol gets a doc comment only when it passes the same test; being public does not earn one.\n\nDo not cite PRD requirement numbers in source code. Traceability to requirements lives in the commit message and task file. Describe the constraint itself, never the requirement number.'
                ;;
            explanatory)
                COMMENT_STYLE_BLOCK=$'## Code Comments\n\nDocument all public symbols, and add short inline comments explaining non-trivial logic blocks and the reasoning behind them. Aim to help a reader unfamiliar with the code follow the intent. Still avoid redundant comments that merely echo a single obvious line.\n\nPRD requirement numbers are acceptable as traceability anchors on public symbols and non-trivial blocks, but every citation must be paired with a plain-language description of what the requirement demands, so the comment survives a renumber even if the number goes stale.'
                ;;
            *)
                COMMENT_STYLE_BLOCK=$'## Code Comments\n\nDocument exported/public symbols with a brief doc comment (godoc, JSDoc, docstring) stating purpose and any non-obvious contract \xe2\x80\x94 one or two sentences, not a full failure-mode narration. Beyond that, comment only when the *why* is non-obvious (a hidden constraint, a subtle invariant, a workaround). Do not narrate line-by-line or restate what the code does.\n\nCite a PRD requirement number only when that requirement is the non-obvious reason for a specific decision, and always state the constraint in words alongside it (for example: "mode 0600 so plaintext API keys are not group/world-readable (req 150)"). Never tag otherwise self-explanatory code with a requirement number; pure traceability belongs in the commit message and task file.'
                ;;
        esac

        COMMENT_STYLE_BLOCK+=$'\n\nA comment never earns a review round of its own. A review whose only findings are comments passes, and the comments stay: comment cleanups are raised only for a file that already carries a code finding in that same round, so they are fixed while that file is being changed anyway. Compiler and tool directives, and comment text deliberately emitted as program output, are outside this policy entirely.'

        sed -i.bak \
            -e '/^\[COMMENT_STYLE_BLOCK\]$/r /dev/stdin' \
            -e '/^\[COMMENT_STYLE_BLOCK\]$/d' \
            "$OUTPUT_FILE" <<<"$COMMENT_STYLE_BLOCK" && rm -f "${OUTPUT_FILE}.bak"
    else
        sed -i.bak "/^\[COMMENT_STYLE_BLOCK\]$/d" "$OUTPUT_FILE" && rm -f "${OUTPUT_FILE}.bak"
    fi
fi

if [[ "$TASKS_SETTING" != "tasks/" ]] && ! grep -q 'configured Tasks dir' "$OUTPUT_FILE"; then
    warn "$AGENT_TEMPLATE_SOURCE has no file-path exception for the configured Tasks dir"
    warn "Add one to $OUTPUT_FILE, or its relative-path rules will forbid writes to $TASKS_SETTING"
fi

# Replace [PATH] and [PROFILE] placeholders
sed -i.bak "s|\[PATH\]|$PRDWISE_PATH|g; s|\[PROFILE\]|$PROFILE|g" "$OUTPUT_FILE" && rm -f "${OUTPUT_FILE}.bak"

# Handle ADR lines
if [[ "$ENABLE_ADRS" == true ]]; then
    sed -i.bak 's/ \[ADR\]//g' "$OUTPUT_FILE" && rm -f "${OUTPUT_FILE}.bak"
else
    sed -i.bak '/\[ADR\]/d' "$OUTPUT_FILE" && rm -f "${OUTPUT_FILE}.bak"
fi

# Append caveman output style rules if selected (skip if defaults already has it)
if [[ "$ENABLE_CAVEMAN" == true ]] && ! grep -q "## Output Style" "$OUTPUT_FILE" 2>/dev/null; then
    echo "" >> "$OUTPUT_FILE"
    cat "$PRDWISE_DIR/templates/caveman.md" >> "$OUTPUT_FILE"
fi

if [[ -n "$EXISTING_AGENT_FILE" ]]; then
    warn "$AGENT_FILE already exists — wrote prdwise template to $OUTPUT_FILE"
    warn "Merge $OUTPUT_FILE into $AGENT_FILE, then delete $OUTPUT_FILE"
    info "Created $OUTPUT_FILE"
else
    info "Created $AGENT_FILE"
fi

# Copy tech-stack template -> docs/tech-stack.md. Lookup: defaults/<profile>/,
# then the profile template.
if [[ ! -f "docs/tech-stack.md" ]]; then
    TECH_STACK_SOURCE="profiles/$PROFILE/tech-stack-template.md"
    if [[ -f "$PRDWISE_DIR/defaults/$PROFILE/tech-stack.md" ]]; then
        TECH_STACK_SOURCE="defaults/$PROFILE/tech-stack.md"
    fi
    cp "$PRDWISE_DIR/$TECH_STACK_SOURCE" "docs/tech-stack.md"
    info "Created docs/tech-stack.md from $TECH_STACK_SOURCE"
else
    warn "docs/tech-stack.md already exists, skipping"
fi

# Copy article style guide for writing profile
if [[ "$PROFILE" == "writing" ]]; then
    if [[ ! -f "docs/article-style-guide.md" ]]; then
        if [[ -f "$PRDWISE_DIR/defaults/article-style-guide.md" ]]; then
            cp "$PRDWISE_DIR/defaults/article-style-guide.md" "docs/article-style-guide.md"
        else
            cp "$PRDWISE_DIR/templates/article-style-guide-template.md" "docs/article-style-guide.md"
        fi
        info "Created docs/article-style-guide.md"
    else
        warn "docs/article-style-guide.md already exists, skipping"
    fi
fi

# Record the tasks dir (read by T and agents). An existing .prdwise is kept.
if [[ ! -f ".prdwise" ]]; then
    printf '%s\n' \
        '# prdwise project settings. tasks_dir: tasks/ or an absolute path.' \
        '# An absolute path is machine-specific.' \
        "tasks_dir=$TASKS_SETTING" > .prdwise
    info "Created .prdwise (tasks_dir=$TASKS_SETTING)"
else
    EXISTING_TASKS_DIR=$(sed -n 's/^tasks_dir=//p' .prdwise | tail -n 1)
    if [[ "${EXISTING_TASKS_DIR:-tasks/}" != "$TASKS_SETTING" ]]; then
        warn ".prdwise already exists with tasks_dir=${EXISTING_TASKS_DIR:-tasks/}; kept it"
        warn "Set tasks_dir=$TASKS_SETTING in .prdwise to use the folder just created"
    else
        warn ".prdwise already exists, skipping"
    fi
fi

# Stamp prdwise sync state into project (used by update-framework.md)
if [[ ! -f ".prdwise-version" ]]; then
    SETUP_DATE=$(date -u +'%Y-%m-%d')
    cat > .prdwise-version <<EOF
# prdwise version stamp
#
# Records when this project was set up with prdwise and the last time
# an update-framework check was run. The agent reads this file to know
# which CHANGELOG.md entries are new since your last sync.
#
# Do not delete: deleting forces a manual setup-date guess on next sync.
# Safe to commit to version control.

setup-date: $SETUP_DATE
last-update-check: $SETUP_DATE
EOF
    info "Created .prdwise-version (records prdwise sync state)"
else
    warn ".prdwise-version already exists, skipping"
fi

# Summary
echo ""
info "Setup complete! (profile: $PROFILE)"
echo ""
echo "Directory structure created:"
echo "  $TASKS_ROOT/"
echo "  ├── index.md"
echo "  ├── next-ids.md"
echo "  ├── details/"
echo "  ├── backlog/"
echo "  ├── cancelled/"
echo "  └── archives/"
echo "  specs/"
echo "  docs/"
if [[ "$ENABLE_ADRS" == true ]]; then
    echo "  adrs/"
fi
if [[ "$PROFILE" == "writing" ]]; then
    echo "  ├── tech-stack.md"
    echo "  └── article-style-guide.md"
else
    echo "  └── tech-stack.md"
fi
echo "  $AGENT_FILE"
echo "  .prdwise"
echo "  .prdwise-version"
echo ""

# Prompt for customization
echo -e "${YELLOW}Next steps:${NC}"
echo ""
if [[ -n "$EXISTING_AGENT_FILE" ]]; then
    echo "1. Merge the new instructions into your existing $AGENT_FILE (setup did not"
    echo "   overwrite it), then delete $OUTPUT_FILE:"
    echo -e "   ${GREEN}\$EDITOR $OUTPUT_FILE $AGENT_FILE${NC}"
else
    echo "1. Customize your agent instructions:"
    echo -e "   ${GREEN}\$EDITOR $AGENT_FILE${NC}"
fi
echo ""
echo "2. Review task categories (adjust prefixes for your project):"
echo -e "   ${GREEN}\$EDITOR $TASKS_ROOT/next-ids.md${NC}"
echo ""
echo "3. Define your tech stack:"
echo -e "   ${GREEN}\$EDITOR docs/tech-stack.md${NC}"
echo ""
echo "4. (Optional) Create symlink for auto-updating agent rules:"
echo -e "   ${GREEN}ln -s $PRDWISE_DIR/agent-task-rules.md docs/agent-task-rules.md${NC}"
echo ""

warn "IMPORTANT: The copied files contain [CUSTOMIZE] sections you must update!"
echo ""

# Ask if user wants to edit now
EDIT_FILE="${OUTPUT_FILE:-$AGENT_FILE}"
read -rp "Open $EDIT_FILE in \$EDITOR now? [Y/n] "
if [[ $REPLY =~ ^[Yy]$ ]] || [[ -z $REPLY ]]; then
    ${EDITOR:-vi} "$EDIT_FILE"
fi

echo ""
echo -e "${YELLOW}Task Categories${NC}"
echo "$TASKS_ROOT/next-ids.md defines how tasks are organized. Each category gets a prefix:"
echo "  - 'g' for backend tasks → g5, g10, g15..."
echo "  - 'm' for docs tasks → m5, m10, m15..."
echo ""
echo "Edit to match YOUR project. Delete categories you won't use, rename others."
echo "Example: a CLI tool might only need 'c' (core) and 'm' (docs)."
echo ""
read -rp "Edit task categories now? [Y/n] "
if [[ $REPLY =~ ^[Yy]$ ]] || [[ -z $REPLY ]]; then
    ${EDITOR:-vi} "$TASKS_ROOT/next-ids.md"
fi

echo ""
read -rp "Open docs/tech-stack.md in \$EDITOR now? [Y/n] "
if [[ $REPLY =~ ^[Yy]$ ]] || [[ -z $REPLY ]]; then
    ${EDITOR:-vi} "docs/tech-stack.md"
fi

echo ""
info "Done! Start by telling your AI what you want to build."
echo ""
echo "Example prompts:"
echo "  New project:  'New project: I want to build [description]'"
echo "  New feature:  'New feature: Add [description] to this project'"
echo ""
