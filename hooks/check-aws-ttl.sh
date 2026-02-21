#!/bin/bash
# Claude Code PreToolUse hook: AWS credential lifecycle management
#
# Checks credential TTL before every Bash tool call and handles refresh
# through the best available method for the current environment.
#
# Customize: replace 'ca' with your credential helper (e.g., aws-vault, saml2aws, etc.)
#
# States handled:
#   - Credentials valid (TTL > 5min)        → pass through (exit 0)
#   - Credentials expiring soon (TTL < 5min) → attempt proactive refresh
#   - Credentials expired (TTL <= 0)         → block + trigger refresh
#   - No credentials file                    → block + instruct user
#   - No session expiration field            → pass through (not our credentials)
#
# Refresh strategies (tried in order):
#   tmux   → tmux display-popup (stays in same window, blocks until done)
#   macOS  → silent refresh (cookies valid?) → iTerm2 tab → Terminal.app tab
#   Linux  → silent refresh (cookies valid?) → instruct user

set -uo pipefail

# --- Configuration ----------------------------------------------------------

AWS_CREDS_FILE="${HOME}/.aws/credentials"
AWS_PROFILE_NAME="${AWS_PROFILE:-your-aws-profile}"
TTL_WARNING=300    # 5 minutes — proactive refresh threshold
TTL_CRITICAL=60    # 1 minute — urgent, definitely block
CA_CMD="${HOME}/.local/bin/ca"   # Customize: path to your credential helper (e.g., aws-vault, saml2aws)
SILENT_TIMEOUT=15  # seconds to wait for non-interactive refresh
REFRESH_FLAG="${HOME}/.claude/.aws-refresh-pending"
REFRESH_FLAG_TTL=120  # seconds before flag is considered stale

# --- Helpers ----------------------------------------------------------------

get_remaining_seconds() {
    [[ -f "$AWS_CREDS_FILE" ]] || { echo "nofile"; return; }

    # Check if our profile exists at all
    if ! grep -q "^\[${AWS_PROFILE_NAME}\]" "$AWS_CREDS_FILE" 2>/dev/null; then
        echo "noprofile"
        return
    fi

    local expiration
    expiration=$(awk -v profile="[$AWS_PROFILE_NAME]" '
        $0 == profile { found=1; next }
        /^\[/ { found=0 }
        found && /session_expiration/ { gsub(/[^0-9]/, "", $NF); print $NF }
    ' "$AWS_CREDS_FILE" 2>/dev/null)

    if [[ -z "$expiration" ]] || ! [[ "$expiration" =~ ^[0-9]+$ ]]; then
        echo "noexpiry"
        return
    fi

    echo $(( expiration - $(date +%s) ))
}

format_remaining() {
    local secs=$1
    if [[ "$secs" -le 0 ]]; then
        echo "EXPIRED"
    elif [[ "$secs" -lt 60 ]]; then
        echo "${secs}s"
    elif [[ "$secs" -lt 3600 ]]; then
        echo "$(( secs / 60 ))m"
    else
        local h=$(( secs / 3600 )) m=$(( (secs % 3600) / 60 ))
        [[ "$m" -gt 0 ]] && echo "${h}h${m}m" || echo "${h}h"
    fi
}

# --- Refresh flag (prevents opening multiple terminal tabs) -----------------

# Check if a refresh terminal tab was recently opened
is_refresh_pending() {
    [[ -f "$REFRESH_FLAG" ]] || return 1

    local flag_ts
    flag_ts=$(cat "$REFRESH_FLAG" 2>/dev/null) || return 1
    [[ "$flag_ts" =~ ^[0-9]+$ ]] || return 1

    local now age
    now=$(date +%s)
    age=$(( now - flag_ts ))

    # Flag is stale — treat as no pending refresh
    [[ "$age" -lt "$REFRESH_FLAG_TTL" ]]
}

set_refresh_pending() {
    mkdir -p "$(dirname "$REFRESH_FLAG")"
    date +%s > "$REFRESH_FLAG" 2>/dev/null
}

clear_refresh_pending() {
    rm -f "$REFRESH_FLAG" 2>/dev/null
}

# --- Refresh strategies -----------------------------------------------------

# tmux popup — synchronous, best UX
refresh_tmux() {
    tmux display-popup \
        -E \
        -w 80 -h 20 \
        -T " AWS Credential Refresh " \
        "$CA_CMD refresh" 2>/dev/null
}

# Silent refresh — non-interactive, works when session cookies are valid
# Returns 0 if credentials are now valid, 1 otherwise
refresh_silent() {
    local pid
    "$CA_CMD" refresh </dev/null &>/dev/null &
    pid=$!

    local elapsed=0
    while kill -0 "$pid" 2>/dev/null && [[ $elapsed -lt $SILENT_TIMEOUT ]]; do
        sleep 1
        elapsed=$((elapsed + 1))
    done

    if kill -0 "$pid" 2>/dev/null; then
        # Still running — waiting for interactive input. Kill it.
        kill "$pid" 2>/dev/null
        wait "$pid" 2>/dev/null
        return 1
    fi

    wait "$pid" 2>/dev/null
    local remaining
    remaining=$(get_remaining_seconds)
    [[ "$remaining" =~ ^-?[0-9]+$ ]] && [[ "$remaining" -gt "$TTL_WARNING" ]]
}

# macOS: open a new tab in the detected terminal emulator
refresh_terminal_tab() {
    # Build a command that shows context before running refresh
    local refresh_cmd
    refresh_cmd="echo ''; echo '========================================'; echo '  AWS Credential Refresh for Claude Code'; echo '========================================'; echo ''; echo 'Claude Code needs valid AWS credentials to'; echo 'communicate with Bedrock. Please authenticate'; echo 'below, then return to your Claude session.'; echo ''; ${CA_CMD} refresh"

    case "${TERM_PROGRAM:-}" in
        iTerm.app)
            osascript -e "
                tell application \"iTerm2\"
                    tell current window
                        create tab with default profile
                        tell current session of current tab
                            write text \"${refresh_cmd}\"
                        end tell
                    end tell
                end tell
            " 2>/dev/null
            ;;
        Apple_Terminal)
            osascript -e "
                tell application \"Terminal\"
                    activate
                    do script \"${refresh_cmd}\"
                end tell
            " 2>/dev/null
            ;;
        vscode)
            # VS Code integrated terminal — can't easily open a new tab
            # via osascript, fall through to manual instructions
            return 1
            ;;
        *)
            # Unknown terminal on macOS — try Terminal.app as fallback
            if [[ "$(uname)" == "Darwin" ]]; then
                osascript -e "
                    tell application \"Terminal\"
                        activate
                        do script \"${refresh_cmd}\"
                    end tell
                " 2>/dev/null
            else
                return 1
            fi
            ;;
    esac
}

# --- Main -------------------------------------------------------------------

remaining=$(get_remaining_seconds)

# Not our credentials to manage — pass through
case "$remaining" in
    nofile|noprofile|noexpiry)
        exit 0
        ;;
esac

# Credentials are healthy — clear any pending refresh flag and pass through
if [[ "$remaining" -gt "$TTL_WARNING" ]]; then
    clear_refresh_pending
    exit 0
fi

# Build status message
if [[ "$remaining" -le 0 ]]; then
    status_msg="AWS credentials EXPIRED — refresh required"
else
    status_msg="AWS credentials expire in $(format_remaining "$remaining")"
fi

# --- tmux environment -------------------------------------------------------

if [[ -n "${TMUX:-}" ]]; then
    echo "$status_msg — opening refresh popup..." >&2
    if refresh_tmux; then
        remaining=$(get_remaining_seconds)
        if [[ "$remaining" =~ ^[0-9]+$ ]] && [[ "$remaining" -gt "$TTL_WARNING" ]]; then
            clear_refresh_pending
            echo "Credentials refreshed. Continuing." >&2
            exit 0
        fi
    fi
    echo "Refresh did not complete. Run your credential helper in a tmux pane." >&2
    exit 1
fi

# --- Non-tmux: try silent first, then terminal tab --------------------------

echo "$status_msg — attempting silent refresh..." >&2
if refresh_silent; then
    clear_refresh_pending
    echo "Credentials refreshed (session cookies were valid). Continuing." >&2
    exit 0
fi

# Silent failed — try opening a terminal tab (macOS only)
if [[ "$(uname)" == "Darwin" ]]; then
    if is_refresh_pending; then
        # A refresh tab was already opened recently — don't open another
        echo "" >&2
        echo ">>> A refresh tab is already open. Authenticate there, then retry. <<<" >&2
        exit 1
    fi

    echo "Interactive login required — opening new terminal tab..." >&2
    if refresh_terminal_tab; then
        set_refresh_pending
        echo "" >&2
        echo ">>> Authenticate in the new tab, then retry this operation. <<<" >&2
        exit 1
    fi
fi

# --- Final fallback ---------------------------------------------------------

echo "" >&2
echo ">>> Open another terminal and run your credential refresh command <<<" >&2
exit 1
