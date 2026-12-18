# AI Workflow — Multi-Tool Agent Skills Architecture

A production-tested, cross-platform **AI Engineering Architecture** and skill catalog for **Claude Code**, **Cursor**, **OpenAI Codex**, **Google Antigravity**, and **Cline**.

All 24 skills live in a single repository (**Single Source of Truth**) and symlink cleanly into every AI coding tool on your machine. Every skill uses **progressive disclosure**, **ephemeral `.ai/` state files**, and **language-adaptive responses** (English by default; automatically matches your prompt or conversation language — e.g. Turkish, German, Spanish).

---

## Core Architecture Principles

1. **Single Source of Truth (SSOT) Across Tools:** Write once in `skills/`, run `./install.sh`, and use the exact same workflow across Claude Code, Cursor, Codex, Antigravity, and Cline. `git pull` updates every tool instantly via symlinks.
2. **Context Hygiene via `.ai/` State Files:** Planning and build memory live in `.ai/decisions.md` and `.ai/spec.md` (automatically hidden via `.git/info/exclude`, never polluting `.gitignore` or commits). You can `/clear` your chat context between planning and implementation without losing a single decision.
3. **Progressive Disclosure:** Heavy reference knowledge (`erdemuslu-react-best-practices`, `erdemuslu-ui-design`) splits into lean entry indexes + focused `references/*.md` files loaded only when needed. High-side-effect skills set `disable-model-invocation: true` so agents never trigger them unprompted.
4. **Evidence-First Quality Gates:** Reviews and side-effect guards require concrete triggers, full-file context, and repo-wide consumer checks — never speculative fluff.
5. **Language-Adaptive Output:** Skill instructions are standardized in English for maximum model precision, while outputs adapt naturally to the language you prompt in.

---

## The 0 → 1 Delivery Pipeline

```text
1. /erdemuslu-frame <idea> ─► Lock gaps & UX states     → .ai/decisions.md
2. /erdemuslu-spec         ─► File map & atomic tasks   → .ai/spec.md
   (Optional: /clear to reset context window)
3. /erdemuslu-implement    ─► Execute tasks + typecheck ([ ] → [x])
4. /erdemuslu-review       ─► 7-lens strict review      → Approve / Changes
5. /erdemuslu-side-effects ─► Verify all repo consumers → 🟢 / 🟡 / 🔴
6. /erdemuslu-commit       ─► Branch + atomic commits   → Approved local git
7. /erdemuslu-pr           ─► Visual PR + Merge Danger  → Copy or open PR
```

Want the entire pipeline delivered hands-off inside an isolated git worktree? Run **`/erdemuslu-autopilot <issue | ticket | prompt>`** — it runs every step autonomously, starts a local dev server, and stops **once** with a test guide and all open questions before committing or opening a PR.

---

## Quick Start

### 1. Clone & Install
```bash
git clone https://github.com/erdemuslu/ai-workflow.git ~/ai-workflow
cd ~/ai-workflow
chmod +x install.sh uninstall.sh hooks/block-dangerous-git.sh hooks/on-stop.sh
./install.sh
```

> Use `./install.sh --no-external` if you only want to link this repository's skills without syncing externally installed skills across tools.

### 2. Supported AI Tools

| Tool | Linked Directory | Invocation |
| :--- | :--- | :--- |
| **Claude Code** | `~/.claude/skills/` | `/erdemuslu-<skill>` |
| **Cursor** | `~/.cursor/skills/` | `/erdemuslu-<skill>` |
| **OpenAI Codex** | `~/.codex/skills/` | `/erdemuslu-<skill>` |
| **Google Antigravity** | `~/.gemini/config/skills/` | `$erdemuslu-<skill>` or natural language |
| **Cline** | `~/.agents/skills/` & `~/.cline/skills/` | `/erdemuslu-<skill>` *(Settings → Features → Enable Skills)* |

### 3. Update & Uninstall
- **Update existing skills:** `git pull origin main` *(symlinks reflect changes immediately)*
- **Link newly added skills:** `git pull origin main && ./install.sh`
- **Unlink all skills from this repo:** `./uninstall.sh`
- **Unlink a single skill:** `./uninstall.sh erdemuslu-smart-rebase`

---

## Optional Safety Hooks & Claude Code Templates

- [`hooks/block-dangerous-git.sh`](hooks/block-dangerous-git.sh) (`PreToolUse` / Bash): deterministically blocks `git push`, `reset --hard`, `clean -f`, `branch -D`, `checkout .`, `checkout -- <path>`, `restore` (except `--staged`/`-S` only), `stash drop/clear`, `--no-verify`, `gh pr merge`, and `gh api .../merge` (including invocations with global options like `git -C <dir> push`).
- [`hooks/on-stop.sh`](hooks/on-stop.sh) (`Stop` hook template): runs `scripts/check.sh` in cloud sessions (`CLAUDE_CODE_REMOTE=true`), exits `2` with failure stderr to send the agent back, and stops cleanly after 3 retries.
- [`templates/`](templates/): ready-to-copy [`repo-claude-settings.json`](templates/repo-claude-settings.json) (`permissions.deny` + `Stop` hook), [`user-claude-settings.json`](templates/user-claude-settings.json) (`autoMode` + strict `sandbox` + `PreToolUse` hook), and [`REVIEW.md`](templates/REVIEW.md).

Register the git safety hook in `~/.claude/settings.json`:
```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "/path/to/ai-workflow/hooks/block-dangerous-git.sh"
          }
        ]
      }
    ]
  }
}
```

---

## Skill Catalog (24 Skills)

Skills marked **Manual** set `disable-model-invocation: true` so they only run when explicitly invoked. Machine-readable metadata for all skills and pipelines is maintained in [`catalog.json`](catalog.json).

### 0 → 1 Delivery Pipeline
| Skill | Mode | Answers the Question |
| :--- | :---: | :--- |
| [`erdemuslu-autopilot`](skills/erdemuslu-autopilot/SKILL.md) | Manual | *"Deliver this bug/feature in an isolated worktree and stop once for me to test."* |
| [`erdemuslu-frame`](skills/erdemuslu-frame/SKILL.md) | Auto | *"What decisions, contracts, and UX states must be locked before coding?"* |
| [`erdemuslu-spec`](skills/erdemuslu-spec/SKILL.md) | Auto | *"What exact files, types, and atomic tasks will we build?"* |
| [`erdemuslu-implement`](skills/erdemuslu-implement/SKILL.md) | Manual | *"Execute `.ai/spec.md` cleanly with typecheck/lint gates and zero scope creep."* |
| [`erdemuslu-walkthrough`](skills/erdemuslu-walkthrough/SKILL.md) | Auto | *"Walk me through what was built, why each choice was made, and what to double-check."* |

### Quality, Security & Review Gates
| Skill | Mode | Answers the Question |
| :--- | :---: | :--- |
| [`erdemuslu-full-audit`](skills/erdemuslu-full-audit/SKILL.md) | Manual | *"Run review, side-effects, frontend, and security audits into one Ready/Blocked scorecard."* |
| [`erdemuslu-review`](skills/erdemuslu-review/SKILL.md) | Auto | *"Strict 7-lens review against base branch, base `REVIEW.md`, and `.ai/spec.md` with concrete triggers and 5-nit cap."* |
| [`erdemuslu-side-effects`](skills/erdemuslu-side-effects/SKILL.md) | Auto | *"Find every repo consumer of changed shared surfaces and prove nothing else broke."* |
| [`erdemuslu-security-audit`](skills/erdemuslu-security-audit/SKILL.md) | Auto | *"OWASP security audit of the diff (or full repo): secrets, XSS/injection, auth/IDOR, PII."* |
| [`erdemuslu-pr-reviewer`](skills/erdemuslu-pr-reviewer/SKILL.md) | Auto | *"Read-only deep review of a GitHub PR URL into copy-paste inline comments."* |
| [`erdemuslu-qa-flow`](skills/erdemuslu-qa-flow/SKILL.md) | Auto | *"Turn branch changes into step-by-step QA user flows, prerequisites, and edge cases."* |
| [`erdemuslu-harness-setup`](skills/erdemuslu-harness-setup/SKILL.md) | Manual | *"Audit 10 harness layers (`CLAUDE.md`, deny rules, sandbox, `check.sh`, Stop hook, `verify`, `REVIEW.md`, CI) and set up approved gaps."* |
| [`erdemuslu-retro-rules`](skills/erdemuslu-retro-rules/SKILL.md) | Manual | *"Scan the last 50 merged PRs and reverts to turn recurring bugs (2+ PRs) into tests, lint rules, or `REVIEW.md` lines."* |

### Frontend Craft & Performance
| Skill | Mode | Answers the Question |
| :--- | :---: | :--- |
| [`erdemuslu-frontend-audit`](skills/erdemuslu-frontend-audit/SKILL.md) | Auto | *"Audit frontend diffs for WCAG a11y, responsive layout, UX states, SEO, and bundle impact."* |
| [`erdemuslu-ui-design`](skills/erdemuslu-ui-design/SKILL.md) | Auto | *"Design, polish, critique, redesign, or extract `DESIGN.md` with anti-slop rules and UX copy."* |
| [`erdemuslu-react-best-practices`](skills/erdemuslu-react-best-practices/SKILL.md) | Auto | *"10-category React, Next.js, TypeScript, TanStack Query, Zustand & Tailwind reference."* |
| [`erdemuslu-perf-audit`](skills/erdemuslu-perf-audit/SKILL.md) | Auto | *"Diagnose browser freezes, re-render storms, layout thrashing, and memory leaks."* |
| [`erdemuslu-prototype`](skills/erdemuslu-prototype/SKILL.md) | Auto | *"Build toggleable A/B/C UI variations or a single-file HTML state sandbox in minutes."* |

### Git & Delivery Automation
| Skill | Mode | Answers the Question |
| :--- | :---: | :--- |
| [`erdemuslu-commit`](skills/erdemuslu-commit/SKILL.md) | Manual | *"Create a branch if on base and commit active changes as clean atomic Conventional Commits."* |
| [`erdemuslu-pr`](skills/erdemuslu-pr/SKILL.md) | Auto | *"Draft a concise PR body with visual summary, Before/After evidence, and Merge Danger."* |
| [`erdemuslu-smart-rebase`](skills/erdemuslu-smart-rebase/SKILL.md) | Manual | *"Rebase safely with a dated backup branch, autostash, semantic conflict resolution, and no auto-push."* |
| [`erdemuslu-root-cause`](skills/erdemuslu-root-cause/SKILL.md) | Auto | *"Hunt regressions git-history-first (blame, pickaxe, bisect) and propose a surgical fix or revert."* |

### Codebase Discovery & Research
| Skill | Mode | Answers the Question |
| :--- | :---: | :--- |
| [`erdemuslu-doc`](skills/erdemuslu-doc/SKILL.md) | Auto | *"Trace any feature 360° end to end with `file:line` anchors, Mermaid diagrams, and hidden rules."* |
| [`erdemuslu-research`](skills/erdemuslu-research/SKILL.md) | Auto | *"Answer technical questions from `node_modules` source/types and official docs pinned to repo versions."* |

---

## Validation & Authoring

Validate all YAML frontmatters, `catalog.json` parity, and sanitization rules in one command:

```bash
python3 scripts/validate.py
```

### Extending With Private / Company Skills
Keep personal or company-specific skills in a separate private repository. Because `install.sh` symlinks individual skill directories (never replacing parent folders), you can layer private skills right beside `ai-workflow` without modifying or leaking anything in this public repo.

---

## License

[MIT](LICENSE) © Erdem Uslu
