#!/usr/bin/env bash
# Claude Code Stop hook template for cloud / long-running sessions.
# Copy to <repo>/.claude/hooks/on-stop.sh and register in <repo>/.claude/settings.json.
# Exit codes: 0 = pass (stop), 2 = check failed (send Claude back with stderr), other = hook error.
set -uo pipefail

# Hooks run outside the local sandbox; only execute automatically in cloud sessions.
[ "${CLAUDE_CODE_REMOTE:-}" = "true" ] || exit 0
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 2

# If checks pass, clear retry counter and let Claude stop.
if bash scripts/check.sh > /tmp/check.log 2>&1 < /dev/null; then
  rm -f /tmp/check.tries
  exit 0
fi

# Cap retries at 3 so an unfixable check does not loop indefinitely.
echo try >> /tmp/check.tries
if [ "$(wc -l < /tmp/check.tries)" -gt 3 ]; then
  rm -f /tmp/check.tries
  echo '{"systemMessage": "scripts/check.sh is still failing after three tries"}'
  exit 0
fi

# Surface failure tail on stderr and keep a non-empty stdout line (avoids false "missing script" detection).
echo "scripts/check.sh failed:" >&2
tail -n 80 /tmp/check.log | tail -c 8000 >&2
echo "If a check is wrong or you can't reach something, don't work around it. Say what's blocking you." >&2
echo "Checks failed"
exit 2
