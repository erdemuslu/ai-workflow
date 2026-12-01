#!/usr/bin/env python3
"""Validate all skills, YAML frontmatter, catalog.json parity, and public sanitization."""

import json
import os
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKILLS_DIR = ROOT / "skills"
CATALOG_PATH = ROOT / "catalog.json"

FORBIDDEN_PATTERNS = [
    ("company-ref", r"\bhubx\w*\b"),
    ("internal-cli", r"\btwg\b"),
    ("internal-ticket-prefix", r"\bCW-\d+\b"),
    ("personal-path", r"/Users/erdemuslu|~/Projects/personal/skills|OmniVault"),
    ("removed-artifact", r"footprint-check|zero-ai-footprint"),
    ("private-names", r"Ali Cang|Berkay|Hüseyin Sarıtaş|Alicngl|BerkayDNZL|huseyinsaritas"),
]


def parse_frontmatter(skill_md: Path) -> dict:
    text = skill_md.read_text(encoding="utf-8")
    m = re.match(r"\A---\n(.*?)\n---", text, re.S)
    if not m:
        raise ValueError(f"Missing YAML frontmatter in {skill_md}")
    # Use ruby's stdlib YAML.safe_load on macOS/Linux when available for strict YAML validation
    res = subprocess.run(
        [
            "ruby",
            "-ryaml",
            "-rjson",
            "-e",
            'puts JSON.generate(YAML.safe_load(STDIN.read))',
        ],
        input=m.group(1),
        text=True,
        capture_output=True,
        check=False,
    )
    if res.returncode != 0:
        raise ValueError(f"Invalid YAML in {skill_md}: {res.stderr.strip()}")
    return json.loads(res.stdout)


def main() -> int:
    errors: list[str] = []

    skill_dirs = sorted(p for p in SKILLS_DIR.iterdir() if p.is_dir())
    parsed_skills: dict[str, dict] = {}

    for skill_dir in skill_dirs:
        skill_md = skill_dir / "SKILL.md"
        if not skill_md.exists():
            errors.append(f"Missing SKILL.md in {skill_dir}")
            continue
        try:
            fm = parse_frontmatter(skill_md)
        except ValueError as exc:
            errors.append(str(exc))
            continue

        if fm.get("name") != skill_dir.name:
            errors.append(
                f"Frontmatter name '{fm.get('name')}' != directory '{skill_dir.name}'"
            )
        if not fm.get("description"):
            errors.append(f"Missing description in {skill_md}")
        parsed_skills[skill_dir.name] = fm

    # Validate catalog.json parity
    if not CATALOG_PATH.exists():
        errors.append("Missing catalog.json")
    else:
        catalog = json.loads(CATALOG_PATH.read_text(encoding="utf-8"))
        catalog_ids = [item["id"] for item in catalog.get("skills", [])]
        if len(catalog_ids) != len(set(catalog_ids)):
            errors.append("Duplicate skill IDs in catalog.json")
        if set(catalog_ids) != set(parsed_skills.keys()):
            missing = set(parsed_skills.keys()) - set(catalog_ids)
            extra = set(catalog_ids) - set(parsed_skills.keys())
            if missing:
                errors.append(f"Skills missing from catalog.json: {sorted(missing)}")
            if extra:
                errors.append(f"Extra skills in catalog.json not on disk: {sorted(extra)}")
        for item in catalog.get("skills", []):
            sid = item["id"]
            if sid in parsed_skills:
                expected_manual = bool(parsed_skills[sid].get("disable-model-invocation"))
                actual_manual = item.get("invocation") == "manual"
                if expected_manual != actual_manual:
                    errors.append(
                        f"Invocation mismatch for {sid}: catalog={item.get('invocation')} vs frontmatter disable-model-invocation={expected_manual}"
                    )

    # Public sanitization check across all tracked/repo files (skip this script itself)
    for root, dirs, files in os.walk(ROOT):
        dirs[:] = [d for d in dirs if d != ".git"]
        for fn in files:
            path = Path(root) / fn
            if path == Path(__file__).resolve():
                continue
            try:
                content = path.read_text(encoding="utf-8")
            except UnicodeDecodeError:
                continue
            for label, pat in FORBIDDEN_PATTERNS:
                for match in re.finditer(pat, content, re.I):
                    line_no = content.count("\n", 0, match.start()) + 1
                    errors.append(
                        f"Sanitization hit [{label}] at {path.relative_to(ROOT)}:{line_no} -> '{match.group(0)}'"
                    )

    if errors:
        print(f"❌ Validation failed with {len(errors)} issue(s):", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print(f"✅ All {len(parsed_skills)} skills validated (YAML, catalog.json parity, zero leaks).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
