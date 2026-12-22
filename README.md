# skills

[![MIT licensed](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![GitHub last commit (branch)](https://img.shields.io/github/last-commit/wolffaxn/skills/main.svg)](https://github.com/wolffaxn/skills)

Personal collection of reusable AI agent skills following the open `SKILL.md` format, compatible with **Antigravity** and **GitHub Copilot CLI**.

## Repository Structure

```text
.
├── .github/
│   ├── CODEOWNERS
│   ├── dependabot.yml
│   ├── stale.yml
│   └── workflows/
│       └── validate.yml
├── AGENTS.md
├── LICENSE
├── Makefile
├── README.md
└── skills/
    ├── bootstrap-agents-md/
    │   └── SKILL.md
    ├── commit-plan/
    │   └── SKILL.md
    ├── harden-github-actions/
    │   └── SKILL.md
    ├── init-repo/
    │   ├── SKILL.md
    │   └── references/
    │       └── templates.md
    └── prepare-release/
        └── SKILL.md
```

## Available Skills

| Skill | Description |
| :--- | :--- |
| [`bootstrap-agents-md`](skills/bootstrap-agents-md/SKILL.md) | Analyzes a repository and creates or updates a concise, tool-agnostic `AGENTS.md` (Antigravity & GitHub Copilot CLI), reporting optional maintenance findings without touching other files. |
| [`commit-plan`](skills/commit-plan/SKILL.md) | Analyzes uncommitted Git changes, runs read-only preflight checks, and outputs an atomic commit order with single-line English Conventional Commit messages and copy-pasteable `git add && git commit` commands. |
| [`harden-github-actions`](skills/harden-github-actions/SKILL.md) | Pins GitHub Actions in workflows and composite actions to verified 40-char commit SHAs, enforces least-privilege `permissions:`, configures Dependabot cooldown/schedule, and reports workflow security risks. |
| [`init-repo`](skills/init-repo/SKILL.md) | Populates an existing Git repository with minimal baseline files (`README.md`, MIT `LICENSE`, `.github/stale.yml`, `.github/CODEOWNERS`, `.gitignore`, and `.github/dependabot.yml` when workflows or manifests exist) without overwriting existing files. |
| [`prepare-release`](skills/prepare-release/SKILL.md) | Prepares a SemVer release by updating `CHANGELOG.md` (Keep a Changelog with compare links) and project version files, running release preflight checks, and outputting copy-pasteable branch, commit, and annotated tag commands. |

## Installation

Works on macOS (Apple Silicon) and Linux (`amd64`).

```sh
make validate   # Validate all skills and SKILL.md frontmatter
make install    # Symlink skills into Antigravity & GitHub Copilot CLI
make status     # Check symlink status for both tools
make uninstall  # Remove symlinks managed by this repository
```

By default, `make install` symlinks each skill under `skills/` into:
- **Antigravity:** `~/.gemini/config/skills/<skill-name>` (override via `AGY_SKILLS_DIR=...`)
- **GitHub Copilot CLI:** `~/.agents/skills/<skill-name>` (override via `COPILOT_SKILLS_DIR=...`)

Existing non-symlink directories are never overwritten.

### Alternative for Antigravity (`skills.json`)

Instead of symlinking into `~/.gemini/config/skills/`, you can register this repository directly in `~/.gemini/config/skills.json`:

```json
{
  "entries": [
    { "path": "~/github/skills/skills" }
  ]
}
```

## License

This project is licensed under the terms of the [MIT license](LICENSE).
