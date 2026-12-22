# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-23

### Added

- Reusable Agent Skills collection compatible with Antigravity and GitHub Copilot CLI:
  - `bootstrap-agents-md`: analyzes a repository and creates or updates a concise, tool-agnostic `AGENTS.md`.
  - `commit-plan`: analyzes uncommitted Git changes and proposes an atomic Conventional Commit sequence.
  - `harden-github-actions`: pins GitHub Actions to verified commit SHAs, enforces least-privilege permissions, configures Dependabot cooldown and update grouping, and reports workflow security risks.
  - `init-repo`: populates an existing Git repository with minimal baseline files (`README.md`, MIT `LICENSE`, `.github/stale.yml`, `.github/CODEOWNERS`, `.gitignore`, and conditional `.github/dependabot.yml`).
  - `prepare-release`: inspects Git history, updates `CHANGELOG.md` and version files, and outputs copy-pasteable release branch, commit, and annotated tag commands.
- `Makefile` with `help`, `validate`, `install`, `uninstall`, and `status` targets to validate `SKILL.md` frontmatter and symlink skills into Antigravity and GitHub Copilot CLI.
- Hardened GitHub Actions CI workflow (`.github/workflows/validate.yml`) running `make validate` with least-privilege permissions and SHA-pinned `actions/checkout`.
- Repository baseline and documentation (`README.md`, `AGENTS.md`, MIT `LICENSE`, `.github/CODEOWNERS`, `.github/dependabot.yml`, `.github/stale.yml`, and `.gitignore`).

[Unreleased]: https://github.com/wolffaxn/skills/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/wolffaxn/skills/releases/tag/v0.1.0
