#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DIR="${SCRIPT_DIR}/skills"

TARGET_DIRS=(
  "${HOME}/.gemini/config/skills"
  "${HOME}/.claude/skills"
  "${HOME}/.cursor/skills"
  "${HOME}/.codex/skills"
  "${HOME}/.agents/skills"
  "${HOME}/.cline/skills"
)

if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  echo "Usage:"
  echo "  ./uninstall.sh                # Unlink all skills belonging to this repository"
  echo "  ./uninstall.sh <skill-name>   # Unlink a single skill (e.g. ./uninstall.sh erdemuslu-smart-rebase)"
  exit 0
fi

echo "🗑️  AI Workflow — Skill Uninstaller"
echo "==================================="

if [ ! -d "$SKILLS_DIR" ]; then
  echo "❌ Error: '$SKILLS_DIR' directory not found."
  exit 1
fi

SPECIFIC_SKILL="${1:-}"

SKILLS_TO_REMOVE=()
if [ -n "$SPECIFIC_SKILL" ] && [ "$SPECIFIC_SKILL" != "--all" ]; then
  SKILLS_TO_REMOVE+=("$SPECIFIC_SKILL")
else
  for skill_path in "$SKILLS_DIR"/*; do
    if [ -d "$skill_path" ]; then
      SKILLS_TO_REMOVE+=("$(basename "$skill_path")")
    fi
  done
fi

if [ ${#SKILLS_TO_REMOVE[@]} -eq 0 ]; then
  echo "ℹ️  No skills found to remove."
  exit 0
fi

removed_count=0

for skill_name in "${SKILLS_TO_REMOVE[@]}"; do
  echo "🧹 Unlinking: $skill_name"
  skill_removed_somewhere=false

  for target_dir in "${TARGET_DIRS[@]}"; do
    destination="${target_dir}/${skill_name}"

    # Remove ONLY symlinks pointing into this repository; never touch real dirs or external skills.
    if [ -L "$destination" ]; then
      link_target="$(readlink "$destination")"
      case "$link_target" in
        "$SKILLS_DIR"/*)
          rm "$destination"
          echo "   ✓ Removed link: $destination"
          skill_removed_somewhere=true
          ;;
        *)
          echo "   ⏭️  Skipped (external link → $link_target): $destination"
          ;;
      esac
    elif [ -e "$destination" ]; then
      echo "   ⏭️  Skipped (real directory, not a symlink): $destination"
    fi
  done

  if [ "$skill_removed_somewhere" = true ]; then
    removed_count=$((removed_count + 1))
  else
    echo "   ℹ️  No linked entries found."
  fi
done

echo "==================================="
echo "✅ Done! Unlinked $removed_count skill(s)."
