#!/usr/bin/env bash
# Claude Code PreToolUse hook (Bash): blocks push and destructive git commands.
# Register in ~/.claude/settings.json:
#   "hooks": {"PreToolUse": [{"matcher": "Bash", "hooks": [{"type": "command",
#     "command": "/path/to/ai-workflow/hooks/block-dangerous-git.sh"}]}]}
set -euo pipefail

INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty')

if [ -z "$COMMAND" ]; then
  exit 0
fi

# "git" followed by optional global options (-C <dir>, -c <k=v>, --git-dir=..., --no-pager ...)
ARG="(\"[^\"]*\"|'[^']*'|[^[:space:]]+)"
GIT="git([[:space:]]+(-[Cc][[:space:]]+${ARG}|--[a-z-]+(=${ARG})?))*[[:space:]]+"

DANGEROUS_PATTERNS=(
  "${GIT}push"
  "${GIT}reset[[:space:]]+--hard"
  "${GIT}clean[[:space:]]+-[a-zA-Z]*f"
  "${GIT}branch[[:space:]]+-D"
  "${GIT}checkout[[:space:]]+\."
  "${GIT}restore[[:space:]]+\."
)

for pattern in "${DANGEROUS_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qE "$pattern"; then
    echo "BLOCKED: '$COMMAND' matches dangerous git pattern. Push/destructive git actions require manual user execution." >&2
    exit 2
  fi
done

exit 0
