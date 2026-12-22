# AGENTS.md

Instructions and context for AI coding agents working in this repository.

## Project Overview

This repository stores personal, reusable **Agent Skills** (`skills/<name>/SKILL.md`) designed to work cleanly across **Antigravity** and **GitHub Copilot CLI**.

- **Format:** Plain Markdown (`SKILL.md`) with minimal YAML frontmatter (`name`, `description`)
- **Tooling:** POSIX shell + `make` (`Makefile`), no build step or external runtime dependencies
- **Platforms:** macOS (Apple Silicon) and Linux (`amd64`)
- **Automation:** GitHub Actions CI (`.github/workflows/validate.yml` running `make validate`) and repository metadata in `.github/` (`CODEOWNERS`, `dependabot.yml`, `stale.yml`)

## Repository Structure

- `skills/<skill-name>/SKILL.md` – Skill definition (required YAML frontmatter + concise procedure)
- `skills/<skill-name>/scripts/` – Optional helper scripts referenced via relative links
- `skills/<skill-name>/references/` – Optional detailed reference docs for progressive disclosure (e.g., `skills/init-repo/references/templates.md`)
- `Makefile` – Targets (`help`, `validate`, `install`, `uninstall`, `status`) to validate and symlink skills into Antigravity and GitHub Copilot CLI
- `README.md` – Skill catalog, repository tree, and installation instructions
- `.github/` – CI validation workflow (`workflows/validate.yml`), repository ownership (`CODEOWNERS`), Dependabot config (`dependabot.yml`), and stale issue policy (`stale.yml`)
- `LICENSE` – MIT License

## Build, Run & Verification Commands

All operations are managed through `Makefile`:

```sh
make validate   # Validate all skill directories and SKILL.md frontmatter
make install    # Symlink skills into Antigravity & GitHub Copilot CLI
make status     # Show symlink status (linked / conflict / missing) for both tools
make uninstall  # Remove only symlinks pointing to this repository
make help       # List available Makefile targets (default target)
```

Default install targets (overridable via Make variables):
- `AGY_SKILLS_DIR` → `~/.gemini/config/skills`
- `COPILOT_SKILLS_DIR` → `~/.agents/skills`

## Authoring Conventions & Important Details

- **Skill Naming:** Lowercase, hyphen-separated directory names (e.g., `commit-plan`). The frontmatter `name` field must match the directory name exactly.
- **Tool-Agnostic Frontmatter:** Keep YAML frontmatter strictly to standard fields (`name`, `description`) so both Antigravity and GitHub Copilot CLI parse it reliably.
- **Trigger Quality (`description`):** Write `description` in third person and state both **what** the skill does and **when** to activate it.
- **Language:** Write `SKILL.md` instructions in English. Where user-facing output is produced, follow the user's language unless the skill specifies a strict target language (e.g., English commit messages).
- **Progressive Disclosure:** Keep `SKILL.md` concise and procedural; move bulky reference material into `references/` and link it relatively.
- **Safety:** Never silently overwrite user files outside this repository; `make install` skips non-symlink targets and `make uninstall` only removes symlinks pointing to this repo.
- **Validation Scope:** `make validate` parses the YAML frontmatter block (`---` … `---`) of every `skills/<name>/SKILL.md` and verifies a closing delimiter, exact single `name` match, non-empty `description`, and that only `name` and `description` keys are present.
- **Commit Messages:** Follow [Conventional Commits](https://www.conventionalcommits.org/) (1 line, English, imperative, ≤ 72 chars, optional scope).

## Agent Guidelines

- Keep edits minimal, idiomatic, and scoped to the requested change.
- Run `make validate` before finishing changes to any skill or the `Makefile`.
- Keep `README.md` (skill table and repository tree) and this `AGENTS.md` updated whenever skills, repository structure, or `Makefile` targets are added or changed.
