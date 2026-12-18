#!/usr/bin/env bash
# Claude Code PreToolUse hook (Bash): deterministically blocks push, merge,
# --no-verify, and destructive git commands that cannot be undone.
# Register in ~/.claude/settings.json:
#   "hooks": {"PreToolUse": [{"matcher": "Bash", "hooks": [{"type": "command",
#     "command": "/path/to/ai-workflow/hooks/block-dangerous-git.sh"}]}]}
set -euo pipefail

INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty')

if [ -z "$COMMAND" ]; then
  exit 0
fi

# Word/command boundary before git or gh
BOUND="(^|[[:space:];&|()])"
# "git" followed by optional global options (-C <dir>, -c <k=v>, --git-dir=..., --no-pager ...)
ARG="(\"[^\"]*\"|'[^']*'|[^[:space:]]+)"
GIT="${BOUND}git([[:space:]]+(-[Cc][[:space:]]+${ARG}|--[a-z-]+(=${ARG})?))*[[:space:]]+"
GH="${BOUND}gh[[:space:]]+"

DANGEROUS_PATTERNS=(
  "${GIT}push([[:space:]]|$)"
  "${GIT}reset[[:space:]]+.*--hard"
  "${GIT}clean[[:space:]]+.*-[a-zA-Z]*f"
  "${GIT}branch[[:space:]]+.*-D([[:space:]]|$)"
  "${GIT}checkout[[:space:]]+\.([[:space:]]|$)"
  "${GIT}checkout[[:space:]]+--[[:space:]]+"
  "${GIT}stash[[:space:]]+(drop|clear)([[:space:]]|$)"
  "${GIT}[^;&|]*[[:space:]]--no-verify([[:space:]]|$)"
  "${GH}pr[[:space:]]+merge([[:space:]]|$)"
  "${GH}api[[:space:]]+[^;&|]*/merge([[:space:]\"'/?]|$)"
)

for pattern in "${DANGEROUS_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qE "$pattern"; then
    echo "BLOCKED: '$COMMAND' matches a destructive or irreversible git/gh pattern. Execute manually after review." >&2
    exit 2
  fi
done

# Block `git restore` unless it only touches the index (--staged / -S) without --worktree / -W.
if echo "$COMMAND" | grep -qE "${GIT}restore([[:space:]]|$)"; then
  if ! echo "$COMMAND" | grep -qE "${GIT}restore[[:space:]]+([^;&|]*[[:space:]])?(--staged|-S)([[:space:]]|$)" \
     || echo "$COMMAND" | grep -qE "${GIT}restore[[:space:]]+([^;&|]*[[:space:]])?(--worktree|-[a-zA-Z]*W)([[:space:]]|$)"; then
    echo "BLOCKED: '$COMMAND' discards uncommitted working-tree changes (git restore). Execute manually if intended." >&2
    exit 2
  fi
fi

exit 0
