#!/bin/bash
# Claude Code status line
# Format: location branch │ S:n M:n ?:n │ $n.nn duration (api time) │ +n -n │ Model [vim] (agent) version @session  aws TTL  ctx n% (tokens)
#
# Context urgency:
#   Normal:   ctx 42% (84k/200k)
#   Warning:  ctx 78%! (156k/200k) 22% left   (>=70%)
#   Critical: ctx 94%!! (188k/200k) 6% left    (>=90%)

# --- Helpers ----------------------------------------------------------------

sanitize_model_name() {
    local raw="$1"
    case "$raw" in
        Opus*|Sonnet*|Haiku*|Claude\ *) echo "$raw"; return ;;
    esac

    local clean="$raw"
    clean="${clean#global.}"
    clean="${clean#anthropic.}"
    clean="${clean#claude-}"

    IFS='-' read -ra parts <<< "$clean"
    local family="${parts[0]}"
    local version=""

    for ((i=1; i<${#parts[@]}; i++)); do
        local p="${parts[$i]}"
        [[ "$p" =~ ^[0-9]{8} ]] || [[ "$p" =~ ^v[0-9] ]] && break
        if [[ "$p" =~ ^[0-9]{1,2}$ ]]; then
            version="${version:+$version.}$p"
        fi
    done

    family="$(echo "${family:0:1}" | tr '[:lower:]' '[:upper:]')${family:1}"
    echo "${family}${version:+ $version}"
}

format_tokens() {
    local t=$1
    if [ "$t" -ge 1000 ]; then
        echo "$(((t + 500) / 1000))k"
    else
        echo "$t"
    fi
}

format_duration() {
    local s=$(($1 / 1000))
    if [ "$s" -lt 60 ]; then
        echo "${s}s"
    elif [ "$s" -lt 3600 ]; then
        echo "$((s / 60))m"
    else
        local h=$((s / 3600)) m=$(((s % 3600) / 60))
        [ "$m" -gt 0 ] && echo "${h}h${m}m" || echo "${h}h"
    fi
}

# --- Parse JSON input -------------------------------------------------------

input=$(cat)

SESSION_ID=$(echo "$input" | jq -r '.session_id // ""')
VERSION=$(echo "$input" | jq -r '.version // ""')
RAW_MODEL=$(echo "$input" | jq -r '.model.display_name // "Claude"')
MODEL_DISPLAY=$(sanitize_model_name "$RAW_MODEL")

# Optional: vim mode and agent name
VIM_MODE=$(echo "$input" | jq -r '.vim.mode // ""')
AGENT_NAME=$(echo "$input" | jq -r '.agent.name // ""')

# Cost and duration
TOTAL_COST=$(echo "$input" | jq -r '.cost.total_cost_usd // 0')
TOTAL_DURATION_MS=$(echo "$input" | jq -r '.cost.total_duration_ms // 0')
API_DURATION_MS=$(echo "$input" | jq -r '.cost.total_api_duration_ms // 0')
LINES_ADDED=$(echo "$input" | jq -r '.cost.total_lines_added // 0')
LINES_REMOVED=$(echo "$input" | jq -r '.cost.total_lines_removed // 0')

# --- Context window ---------------------------------------------------------

CONTEXT_SIZE=$(echo "$input" | jq -r '.context_window.context_window_size // 200000')
USED_PCT_RAW=$(echo "$input" | jq -r '.context_window.used_percentage // null')

if [ "$USED_PCT_RAW" != "null" ]; then
    CTX_PERCENT=$(echo "$USED_PCT_RAW" | cut -d. -f1)
    REMAINING_PERCENT=$(echo "$input" | jq -r '.context_window.remaining_percentage // 100' | cut -d. -f1)
    CURRENT_USAGE=$(echo "$input" | jq -r '.context_window.current_usage // null')
    if [ "$CURRENT_USAGE" != "null" ]; then
        CURRENT_INPUT=$(echo "$CURRENT_USAGE" | jq -r '.input_tokens // 0')
        CACHE_CREATION=$(echo "$CURRENT_USAGE" | jq -r '.cache_creation_input_tokens // 0')
        CACHE_READ=$(echo "$CURRENT_USAGE" | jq -r '.cache_read_input_tokens // 0')
        CURRENT_TOKENS=$((CURRENT_INPUT + CACHE_CREATION + CACHE_READ))
    else
        CURRENT_TOKENS=$((CTX_PERCENT * CONTEXT_SIZE / 100))
    fi
else
    CURRENT_USAGE=$(echo "$input" | jq -r '.context_window.current_usage // null')
    if [ "$CURRENT_USAGE" != "null" ]; then
        CURRENT_INPUT=$(echo "$CURRENT_USAGE" | jq -r '.input_tokens // 0')
        CACHE_CREATION=$(echo "$CURRENT_USAGE" | jq -r '.cache_creation_input_tokens // 0')
        CACHE_READ=$(echo "$CURRENT_USAGE" | jq -r '.cache_read_input_tokens // 0')
        CURRENT_TOKENS=$((CURRENT_INPUT + CACHE_CREATION + CACHE_READ))
    else
        INPUT_TOKENS=$(echo "$input" | jq -r '.context_window.total_input_tokens // 0')
        OUTPUT_TOKENS=$(echo "$input" | jq -r '.context_window.total_output_tokens // 0')
        CURRENT_TOKENS=$((INPUT_TOKENS + OUTPUT_TOKENS))
    fi
    if [ "$CONTEXT_SIZE" -gt 0 ] 2>/dev/null; then
        CTX_PERCENT=$((CURRENT_TOKENS * 100 / CONTEXT_SIZE))
    else
        CTX_PERCENT=0
    fi
    REMAINING_PERCENT=$((100 - CTX_PERCENT))
fi

CURRENT_DISPLAY=$(format_tokens "$CURRENT_TOKENS")
CONTEXT_SIZE_DISPLAY=$(format_tokens "$CONTEXT_SIZE")

if [ "$CTX_PERCENT" -ge 90 ]; then
    CTX_DISPLAY="ctx ${CTX_PERCENT}%!! (${CURRENT_DISPLAY}/${CONTEXT_SIZE_DISPLAY}) ${REMAINING_PERCENT}% left"
elif [ "$CTX_PERCENT" -ge 70 ]; then
    CTX_DISPLAY="ctx ${CTX_PERCENT}%! (${CURRENT_DISPLAY}/${CONTEXT_SIZE_DISPLAY}) ${REMAINING_PERCENT}% left"
else
    CTX_DISPLAY="ctx ${CTX_PERCENT}% (${CURRENT_DISPLAY}/${CONTEXT_SIZE_DISPLAY})"
fi

# --- Format segments --------------------------------------------------------

DURATION=$(format_duration "$TOTAL_DURATION_MS")
API_DURATION=$(format_duration "$API_DURATION_MS")
COST_DISPLAY=$(printf "\$%.2f" "$TOTAL_COST")

# Duration display: wall time with API time if available
if [ "$API_DURATION_MS" -gt 0 ] 2>/dev/null; then
    DURATION_DISPLAY="${DURATION} (api ${API_DURATION})"
else
    DURATION_DISPLAY="$DURATION"
fi

# Version display
VERSION_DISPLAY=""
if [ -n "$VERSION" ]; then
    VERSION_DISPLAY="v${VERSION}"
fi

# Lines changed (only if non-zero)
LINES_DISPLAY=""
if [ "$LINES_ADDED" -gt 0 ] || [ "$LINES_REMOVED" -gt 0 ]; then
    LINES_DISPLAY="+${LINES_ADDED} -${LINES_REMOVED}"
fi

# Model tag: include vim mode or agent name if present
MODEL_TAG="$MODEL_DISPLAY"
if [ -n "$VIM_MODE" ]; then
    MODEL_TAG="${MODEL_TAG} [${VIM_MODE}]"
fi
if [ -n "$AGENT_NAME" ]; then
    MODEL_TAG="${MODEL_TAG} (${AGENT_NAME})"
fi

SHORT_SESSION="$SESSION_ID"

# --- AWS credential TTL -----------------------------------------------------

AWS_TTL_DISPLAY=""
AWS_CREDS_FILE="${HOME}/.aws/credentials"
AWS_PROFILE_NAME="${AWS_PROFILE:-your-aws-profile}"

if [ -f "$AWS_CREDS_FILE" ]; then
    EXPIRATION=$(awk -v profile="[$AWS_PROFILE_NAME]" '
        $0 == profile { found=1; next }
        /^\[/ { found=0 }
        found && /session_expiration/ { gsub(/[^0-9]/, "", $NF); print $NF }
    ' "$AWS_CREDS_FILE" 2>/dev/null)

    if [ -n "$EXPIRATION" ] && [ "$EXPIRATION" -gt 0 ] 2>/dev/null; then
        NOW=$(date +%s)
        REMAINING=$((EXPIRATION - NOW))
        if [ "$REMAINING" -le 0 ]; then
            AWS_TTL_DISPLAY="aws EXPIRED"
        elif [ "$REMAINING" -lt 60 ]; then
            AWS_TTL_DISPLAY="aws ${REMAINING}s"
        elif [ "$REMAINING" -lt 3600 ]; then
            AWS_TTL_DISPLAY="aws $((REMAINING / 60))m"
        else
            local_h=$((REMAINING / 3600))
            local_m=$(((REMAINING % 3600) / 60))
            if [ "$local_m" -gt 0 ]; then
                AWS_TTL_DISPLAY="aws ${local_h}h${local_m}m"
            else
                AWS_TTL_DISPLAY="aws ${local_h}h"
            fi
        fi
    fi
fi

# --- Git info (cached for performance) --------------------------------------

GIT_CACHE_FILE="/tmp/.claude-statusline-git-$$"
GIT_CACHE_TTL=5  # seconds

refresh_git_cache() {
    local now
    now=$(date +%s)
    if [ -f "$GIT_CACHE_FILE" ]; then
        local cached_time
        cached_time=$(head -1 "$GIT_CACHE_FILE")
        if [ $((now - cached_time)) -lt "$GIT_CACHE_TTL" ]; then
            return 0
        fi
    fi

    local staged modified untracked_raw untracked branch repo_display
    staged=$(git diff --cached --name-only 2>/dev/null | wc -l | tr -d ' ')
    modified=$(git diff --name-only 2>/dev/null | wc -l | tr -d ' ')
    untracked_raw=$(git ls-files --others --exclude-standard 2>/dev/null | wc -l | tr -d ' ')
    if [ "$untracked_raw" -ge 100 ]; then
        untracked="99+"
    else
        untracked="$untracked_raw"
    fi
    branch=$(git branch --show-current 2>/dev/null || echo "detached")

    local repo_path current_dir
    repo_path=$(git rev-parse --show-toplevel 2>/dev/null)
    current_dir=$(pwd)

    if [ "$repo_path" = "$HOME" ]; then
        if [ "$current_dir" = "$HOME" ]; then
            repo_display="\$HOME"
        else
            repo_display="\$HOME/${current_dir#$HOME/}"
        fi
    elif [ "$(dirname "$repo_path")" = "$HOME" ]; then
        repo_display=$(basename "$repo_path")
    else
        local repo_name parent_name grandparent_name
        repo_name=$(basename "$repo_path")
        parent_name=$(basename "$(dirname "$repo_path")")
        grandparent_name=$(basename "$(dirname "$(dirname "$repo_path")")")
        if [ -z "$grandparent_name" ] || [ "$grandparent_name" = "/" ]; then
            repo_display="\$HOME/${parent_name}/${repo_name}"
        else
            repo_display="${grandparent_name}/${parent_name}/${repo_name}"
        fi
    fi

    {
        echo "$now"
        echo "$repo_display"
        echo "$branch"
        echo "$staged"
        echo "$modified"
        echo "$untracked"
    } > "$GIT_CACHE_FILE"
}

# --- Build output -----------------------------------------------------------

if git rev-parse --git-dir > /dev/null 2>&1; then
    refresh_git_cache

    {
        read -r _timestamp
        read -r REPO_DISPLAY
        read -r BRANCH
        read -r STAGED
        read -r MODIFIED
        read -r UNTRACKED
    } < "$GIT_CACHE_FILE"

    GIT_STATUS="S:${STAGED} M:${MODIFIED} ?:${UNTRACKED}"

    OUTPUT="$REPO_DISPLAY $BRANCH │ $GIT_STATUS │ $COST_DISPLAY $DURATION_DISPLAY"
    [ -n "$LINES_DISPLAY" ] && OUTPUT="$OUTPUT │ $LINES_DISPLAY"
    OUTPUT="$OUTPUT │ $MODEL_TAG"
    [ -n "$VERSION_DISPLAY" ] && OUTPUT="$OUTPUT $VERSION_DISPLAY"
    OUTPUT="$OUTPUT @$SHORT_SESSION"
    [ -n "$AWS_TTL_DISPLAY" ] && OUTPUT="$OUTPUT  $AWS_TTL_DISPLAY"
    OUTPUT="$OUTPUT          $CTX_DISPLAY"
else
    CURRENT_DIR=$(echo "$input" | jq -r '.workspace.current_dir // "unknown"')
    DIR_NAME="${CURRENT_DIR##*/}"

    OUTPUT="$DIR_NAME │ $COST_DISPLAY $DURATION_DISPLAY"
    [ -n "$LINES_DISPLAY" ] && OUTPUT="$OUTPUT │ $LINES_DISPLAY"
    OUTPUT="$OUTPUT │ $MODEL_TAG"
    [ -n "$VERSION_DISPLAY" ] && OUTPUT="$OUTPUT $VERSION_DISPLAY"
    OUTPUT="$OUTPUT @$SHORT_SESSION"
    [ -n "$AWS_TTL_DISPLAY" ] && OUTPUT="$OUTPUT  $AWS_TTL_DISPLAY"
    OUTPUT="$OUTPUT          $CTX_DISPLAY"
fi

echo "$OUTPUT"
