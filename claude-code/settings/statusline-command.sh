#!/usr/bin/env bash
# Claude Code status line script
# Layout: [⌚ HH:MM:SS] | /path | [branch] | <emoji> model-name (quota%)
# Sections separated by |, model name displayed in blue, unique emoji per model

input=$(cat)

# Force C locale so printf "%.0f" accepts a "." decimal separator (pt_BR uses ",")
# and date output stays predictable.
export LC_ALL=C

# Format a Unix epoch, portably: GNU date (Linux) uses "-d @<epoch>", BSD date
# (macOS) uses "-r <epoch>". Try GNU first, fall back to BSD; empty on failure.
fmt_epoch() {
    date -d "@$1" +"$2" 2>/dev/null || date -r "$1" +"$2" 2>/dev/null
}

# ANSI color codes
BLUE='\033[34m'
YELLOW='\033[33m'
RESET='\033[0m'

# 1. Current time
time_str=$(date +%H:%M:%S)

# 2. Current working directory (replace $HOME with ~)
cwd=$(echo "$input" | jq -r '.cwd // .workspace.current_dir // ""')
if [ -z "$cwd" ]; then
    cwd=$(pwd)
fi
cwd_display=$(basename "$cwd")

# 3. Git branch from workspace git_worktree or git command
git_branch=$(echo "$input" | jq -r '.workspace.git_worktree // empty')
if [ -z "$git_branch" ]; then
    git_branch=$(git -C "$cwd" --no-optional-locks branch --show-current 2>/dev/null)
fi
if [ -n "$git_branch" ]; then
    # Check for uncommitted changes (modified or untracked files)
    if [ -z "$(git -C "$cwd" --no-optional-locks status --porcelain 2>/dev/null)" ]; then
        sync_indicator=$'\033[32m'"✓"$'\033[0m'
    else
        sync_indicator=$'\033[31m'"✗"$'\033[0m'
    fi
    branch_str="[$git_branch $sync_indicator]"
else
    branch_str=""
fi

# 4. Model name and emoji
model_id=$(echo "$input" | jq -r '.model.id // empty')
model_display=$(echo "$input" | jq -r '.model.display_name // empty')
if [ -z "$model_id" ]; then
    model_id="unknown"
fi
if [ -z "$model_display" ]; then
    model_display="$model_id"
fi

# Assign an emoji per model family from the cli-spinner star sequence (· ✢ ✳ ✴ ✵ ✶ ✻ ✽),
# fuller star for more capable models
case "$model_id" in
    claude-fable-*                   ) model_emoji="✽" ;;  # Fable: fullest star
    claude-opus-*                    ) model_emoji="✵" ;;  # Opus
    claude-sonnet-*                  ) model_emoji="✳" ;;  # Sonnet
    claude-haiku-*                   ) model_emoji="✢" ;;  # Haiku: lightest star
    *                                 ) model_emoji="·" ;;  # Fallback: unknown model
esac

# 5. Usage percentage: prefer rate_limits 5-hour, then rate_limits 7-day (weekly),
# fall back to context_window used_percentage
quota=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
if [ -n "$quota" ]; then
    quota_display=$(printf "%.0f" "$quota")
    resets_at=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
else
    quota=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
    if [ -n "$quota" ]; then
        quota_display=$(printf "%.0f" "$quota")
        resets_at=$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at // empty')
    else
        quota=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
        if [ -n "$quota" ]; then
            quota_display=$(printf "%.0f" "$quota")
            resets_at=""
        else
            quota_display=""
            resets_at=""
        fi
    fi
fi

# Label: the reset time for a rate-limit window, or "ctx" for the context-window fallback.
# resets_at is Unix epoch seconds.
if [ -n "$resets_at" ]; then
    reset_fmt=$(fmt_epoch "$resets_at" "%Y-%m-%d %H:%M")
    quota_label="resets at ${reset_fmt}"
else
    quota_label="ctx"
fi

build_bar() {
    local pct=$1
    local total=20
    local filled=$(( pct * total / 100 ))
    local bar=""
    for ((i=0; i<total; i++)); do
        if [ $i -lt $filled ]; then
            bar="${bar}█"
        else
            bar="${bar}░"
        fi
    done
    printf "%s" "$bar"
}

if [ -n "$quota_display" ]; then
    bar=$(build_bar "$quota_display")
    model_quota_str=" ${bar} ${quota_display}% (${quota_label})"
else
    model_quota_str=""
fi

# Build the status line: sections separated by |
# Time | path | branch (if any) | emoji model (quota%)
if [ -n "$branch_str" ]; then
    printf "⌚ %s | \033[33m📁\033[0m %s %s | %s\033[34m%s\033[0m%s\n" \
        "$time_str" "$cwd_display" "$branch_str" \
        "$model_emoji " "$model_display" "$model_quota_str"
else
    printf "⌚ %s | \033[33m📁\033[0m %s | %s\033[34m%s\033[0m%s\n" \
        "$time_str" "$cwd_display" \
        "$model_emoji " "$model_display" "$model_quota_str"
fi
