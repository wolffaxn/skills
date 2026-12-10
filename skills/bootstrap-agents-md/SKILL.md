---
name: bootstrap-agents-md
description: >-
  Analyzes a repository and creates or carefully updates a concise,
  tool-agnostic AGENTS.md at the repository root compatible with Antigravity
  and GitHub Copilot CLI, then reports optional maintenance findings without
  modifying other files. Use when the user asks to analyze a repository,
  create or update AGENTS.md, or onboard AI coding agents to a project.
---

# Bootstrap `AGENTS.md`

Inspect a repository thoroughly and create or update a concise, high-signal, tool-agnostic `AGENTS.md` at the repository root that works cleanly with both **Antigravity** and **GitHub Copilot CLI**.

## Strict Scope & Safety Rules

- Only create or edit `AGENTS.md` at the repository root.
- **Never** modify application code, build files, CI configs, or other instruction files (`GEMINI.md`, `.github/copilot-instructions.md`) during this skill.
- **Never** execute state-mutating Git commands (`git add`, `git commit`, etc.).
- **No hallucinated commands:** Every build, test, lint, or run command documented in `AGENTS.md` must be verified against actual files in the repository (e.g., `Makefile`, `package.json`, `flake.nix`, `Cargo.toml`, `pyproject.toml`, CI workflows).

## Procedure

### 1. Inspect the Repository

Explore the repository with read-only commands and file reads:

1. **Top-level layout:** List tracked/visible files up to depth 3–4 (excluding `.git`, `node_modules`, build output directories).
2. **Existing agent instructions:** Check for `AGENTS.md`, `GEMINI.md`, `.github/copilot-instructions.md`, and `.agents/` or `.github/skills/`.
3. **Tech stack & build tooling:** Read relevant manifests and configs (`README.md`, `go.mod`, `package.json`, `Cargo.toml`, `pyproject.toml`, `flake.nix`, `Makefile`, `Dockerfile`, `.envrc`, `.gitignore`, `VERSION`, `CHANGELOG.md`).
4. **CI/CD & automation:** Read `.github/workflows/*`, `.github/dependabot.yml`, or equivalent CI configs to extract authoritative verification commands and release/maintenance conventions.
5. **Commit conventions:** Inspect recent commits (`git log -n 10 --oneline`) to identify commit message style (e.g., Conventional Commits, scopes).

### 2. Handle Existing Instruction Files & Monorepos

- **Existing `AGENTS.md`:** Diff its claims against the current repository state. Update outdated paths, versions, commands, or CI steps surgically while **preserving** handwritten team rules, domain caveats, and custom guidelines.
- **Existing `GEMINI.md` or `.github/copilot-instructions.md`:** Do not delete or overwrite them. Note their presence in the final response and offer to consolidate them into `AGENTS.md` as a single source of truth.
- **Monorepos:** If the repository contains multiple independent sub-projects with distinct toolchains, create a root `AGENTS.md` covering repo-wide structure and shared tooling, and briefly suggest in the response whether per-package `AGENTS.md` files would add value — never create sub-directory `AGENTS.md` files unprompted.

### 3. Determine Language & Formatting

- **Language of `AGENTS.md`:** Match the primary language of the target repository (based on `README.md`, code comments, and commit messages; default to **English** when mixed or unclear).
- **Tool-agnostic format:** Plain GitHub-flavored Markdown with **no** tool-specific YAML frontmatter so both Antigravity and GitHub Copilot CLI load it cleanly.
- **Concise & high-signal (~50–100 lines):** Skip generic programming advice the agent already knows. Focus strictly on repository-specific structure, commands, constraints, and pitfalls.

### 4. Write or Update `AGENTS.md`

Include these sections (omit or merge any section that adds no value for a tiny repo):

1. **Project Overview:** One-paragraph summary + bullet list of primary language/runtime, build/dev environment, containerization/packaging, and CI/CD.
2. **Repository Structure:** Compact bullet list of key files and directories with their roles.
3. **Build, Run & Verification Commands:** Concrete, verified shell commands grouped by tool (e.g., Nix, language toolchain, Make/Docker, linter/test commands).
4. **Conventions & Important Details:** Project-specific rules and gotchas (version single-source-of-truth, lockfile handling, sandbox/offline constraints, coupled rename points, ignored/generated artifacts, commit message convention).
5. **Agent Guidelines:** Concrete expectations for agents working in this repo (keep changes minimal/idiomatic, which verification commands to run after edits, and keeping `AGENTS.md` in sync when structure or commands change).

### 5. Report Summary & Optional Findings

Write the chat response in the **user's language**:

1. Confirm whether `AGENTS.md` was created or updated, with a concise summary of what is covered (and note consolidation or monorepo suggestions if applicable).
2. Add a compact **Notable Findings / Optional Improvements** section **only** when genuine issues were spotted during analysis (e.g., missing tests, Makefile typos, deprecated config syntax, unpinned CI actions, stale lockfiles, missing CI lint/test steps). Keep items actionable and do not modify those files unless the user asks.

### 6. Self-Check Before Answering

Verify before responding:
- `AGENTS.md` contains no tool-specific frontmatter.
- Every file path and command mentioned in `AGENTS.md` actually exists in the repository.
- If `AGENTS.md` already existed, custom user/team rules were preserved.
- No files other than root `AGENTS.md` were modified and no mutating Git commands were run.
