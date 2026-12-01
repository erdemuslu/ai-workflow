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

SYNC_EXTERNAL=true
for arg in "$@"; do
  case "$arg" in
    --no-external)
      SYNC_EXTERNAL=false
      ;;
    -h|--help)
      echo "Usage:"
      echo "  ./install.sh                # Symlink all skills in this repo + sync external skills across AI tools"
      echo "  ./install.sh --no-external  # Symlink only the skills in this repo"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg (use --help for usage)" >&2
      exit 1
      ;;
  esac
done

echo "🚀 AI Workflow — Multi-Tool Skill Installer"
echo "==========================================="

if [ ! -d "$SKILLS_DIR" ]; then
  echo "❌ Error: '$SKILLS_DIR' directory not found."
  exit 1
fi

# 1. Ensure target directories exist
for target_dir in "${TARGET_DIRS[@]}"; do
  mkdir -p "$target_dir"
done

# 2. Symlink every skill from this repository
installed_count=0
for skill_path in "$SKILLS_DIR"/*; do
  if [ -d "$skill_path" ]; then
    skill_name="$(basename "$skill_path")"
    echo "📦 Linking: $skill_name"

    for target_dir in "${TARGET_DIRS[@]}"; do
      destination="${target_dir}/${skill_name}"

      # Back up an existing real directory instead of deleting it
      if [ -d "$destination" ] && [ ! -L "$destination" ]; then
        backup="${destination}.bak-$(date +%Y%m%d%H%M%S)"
        mv "$destination" "$backup"
        echo "   ⚠️  Moved existing directory to backup: $backup"
      fi

      # Clean up broken symlinks
      if [ -L "$destination" ] && [ ! -e "$destination" ]; then
        rm -f "$destination"
      fi

      ln -sfn "$skill_path" "$destination"
    done
    installed_count=$((installed_count + 1))
  fi
done

# 3. Optional: propagate externally installed skills (e.g. ~/.agents/skills or ~/.claude/skills)
#    to all other AI agent directories so every tool stays in sync
external_count=0
if [ "$SYNC_EXTERNAL" = true ]; then
  synced_externals=" "
  EXTERNAL_SOURCES=(
    "${HOME}/.agents/skills"
    "${HOME}/.claude/skills"
  )

  for src_dir in "${EXTERNAL_SOURCES[@]}"; do
    if [ -d "$src_dir" ]; then
      for ext_path in "$src_dir"/*; do
        if [ -d "$ext_path" ]; then
          ext_name="$(basename "$ext_path")"

          if [ -d "${SKILLS_DIR}/${ext_name}" ]; then
            continue
          fi
          case "$synced_externals" in
            *" ${ext_name} "*) continue ;;
          esac

          real_ext_path="$(cd "$ext_path" 2>/dev/null && pwd -P || true)"
          if [ -z "$real_ext_path" ] || [ ! -d "$real_ext_path" ]; then
            continue
          fi

          echo "🔗 Syncing external skill: $ext_name"
          for target_dir in "${TARGET_DIRS[@]}"; do
            destination="${target_dir}/${ext_name}"

            if [ -L "$destination" ] && [ ! -e "$destination" ]; then
              rm -f "$destination"
            fi

            if [ -e "$destination" ]; then
              dest_real="$(cd "$destination" 2>/dev/null && pwd -P || true)"
              if [ "$dest_real" = "$real_ext_path" ]; then
                continue
              fi
              if [ ! -L "$destination" ]; then
                echo "   ⏭️  Skipped (real directory exists): $destination"
                continue
              fi
            fi

            ln -sfn "$real_ext_path" "$destination"
          done
          synced_externals="${synced_externals}${ext_name} "
          external_count=$((external_count + 1))
        fi
      done
    fi
  done
fi

echo "==========================================="
if [ "$SYNC_EXTERNAL" = true ]; then
  echo "✅ Done! Linked $installed_count repo skills (+ synced $external_count external skills)."
else
  echo "✅ Done! Linked $installed_count repo skills."
fi
echo ""
echo "Supported & Linked Directories:"
echo " - Google Antigravity : ~/.gemini/config/skills/"
echo " - Claude Code        : ~/.claude/skills/"
echo " - Cursor             : ~/.cursor/skills/"
echo " - OpenAI Codex       : ~/.codex/skills/"
echo " - Cline (~/.agents)  : ~/.agents/skills/"
echo " - Cline (~/.cline)   : ~/.cline/skills/"
