#!/usr/bin/env bash

CURRENT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$CURRENT_DIR/utils.sh"

CURRENT_SESSION="$(tmux display -p '#{session_name}')"

# Detect if we're inside ANY floax popup session (name starts with scratch prefix)
SESSION_PREFIX="$(envvar_value FLOAX_SESSION_NAME)"
if [ -z "$SESSION_PREFIX" ]; then
    SESSION_PREFIX="$DEFAULT_SESSION_NAME"
fi

if [[ "$CURRENT_SESSION" == "${SESSION_PREFIX}"* ]]; then
    unset_bindings

    if [ -z "$FLOAX_TITLE" ]; then
        FLOAX_TITLE="$DEFAULT_TITLE"
    fi

    tmux setenv -g FLOAX_TITLE "$FLOAX_TITLE"
    tmux detach-client
else
    FLOAX_SESSION_NAME="$(resolve_session_name)"
    tmux setenv -g ORIGIN_SESSION "$CURRENT_SESSION"
    set_bindings

    # Check if the session exists
    if tmux has-session -t "$FLOAX_SESSION_NAME" 2>/dev/null; then
        tmux_popup
    else
        # Create a new session and attach to it
        tmux new-session -d -c "$(tmux display-message -p '#{pane_current_path}')" -s "$FLOAX_SESSION_NAME"
        tmux set-option -t "$FLOAX_SESSION_NAME" status off
        tmux_popup
    fi
fi
