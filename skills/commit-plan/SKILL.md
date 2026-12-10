---
name: commit-plan
description: >-
  Analyzes uncommitted working tree changes and proposes a logical, atomic
  commit sequence with single-line English Conventional Commit messages and
  ready-to-run git add/commit commands without modifying git state. Use when
  the user asks for a commit plan, commit order, commit messages, or how to
  group uncommitted changes before committing manually.
---

# Commit Plan

Create a clean, logical sequence of atomic commits for all current uncommitted changes in a Git repository, including single-line English Conventional Commit messages and copy-pasteable terminal commands.

## Strict Read-Only Rule

- **Never** execute state-mutating Git commands (`git add`, `git commit`, `git restore`, `git reset`, `git checkout`, `git rm`, `git stash`, etc.).
- Only inspect repository state with read-only commands. The user always executes the commits themselves.

## Procedure

### 1. Inspect Repository State

Run read-only Git inspection commands:

```sh
git status --porcelain=v1 -uall -b
git diff --stat
git diff --cached --stat
git log -n 10 --oneline
git tag --sort=-creatordate | head -n 5
```

- If there are no uncommitted or untracked changes, tell the user the working tree is clean and stop.
- Inspect diffs (`git diff` / `git diff --cached`) whenever file names alone are not enough to determine logical grouping, detect mixed concerns within a single file, or verify whether an already-tagged `CHANGELOG.md` section was edited.

### 2. Run Preflight Checks

Check for the following issues silently. Include a compact **Preflight Warnings** section at the top of the response **only** when at least one warning applies:

1. **Pre-staged changes in index:** If any entry in `git status --porcelain=v1` has a non-space, non-`?` index column (`X`), warn that copy-pasting step 1's `git add && git commit` would accidentally include already-staged changes, and recommend running `git restore --staged .` first.
2. **Suspicious secrets or build artifacts:** Flag untracked or modified files that look like credentials/secrets (e.g., `.env`, `*.pem`, `*.key`, `*secret*`, `*token*`, `credentials*`) or generated artifacts (e.g., `result`, `.direnv`, compiled binaries, `dist/`, `node_modules/`). Exclude obvious secrets/artifacts from the commit steps unless clearly intentional.
3. **Working directly on default branch:** If `HEAD` is on `main` or `master`, add a short reminder in case a feature, fix, or release branch is preferred.
4. **Mixed concerns in one file:** If a single file contains two clearly independent changes, flag it and recommend interactive staging (`git add -p -- <file>`).
5. **Edits to an already-tagged `CHANGELOG.md` section:** If `CHANGELOG.md` was modified under a version heading that already matches an existing Git tag (e.g., `v0.2.0`), warn before committing so released history is not rewritten accidentally.

### 3. Group Changes Into Atomic Commits

Arrange commits in dependency order so each commit leaves the repository coherent:

1. Core refactoring, build configuration, or dependency updates
2. Application changes and bug fixes
3. Tests (paired with the feature/fix when tightly coupled, or directly after)
4. CI/CD workflows and repository tooling
5. Documentation (`README.md`, `AGENTS.md`, etc.)
6. Release metadata (`CHANGELOG.md`, `VERSION`) — always last

Guidelines:
- Account for every intended modified, deleted, or untracked file from `git status`.
- Keep tightly coupled files in one commit (e.g., `VERSION` + `CHANGELOG.md`, or a small helper change + its unit test) rather than artificially splitting.

### 4. Draft Commit Messages

- **Language:** Always **English**.
- **Format:** Single line only (no multi-line body), **max 72 characters**.
- **Convention:** Conventional Commits (`<type>(<scope>): <subject>` or `<type>: <subject>` when a scope adds no clarity):
  - Standard types: `feat`, `fix`, `refactor`, `test`, `docs`, `ci`, `chore`, `build`, `perf`, `style`.
  - Reuse scopes already established in `git log` when they fit.
  - Use imperative present tense, start `<subject>` lowercase, and omit any trailing period.

### 5. Format Output

- Write headings, explanations, and warnings in the **user's language**; keep all commit messages strictly in **English**.
- If any preflight warning triggered, display a compact **Preflight Warnings** block first.
- Present a numbered list of commits. For each commit, include:
  - Short descriptive title
  - Affected file paths
  - The 1-line English commit message
  - A copy-pasteable shell block:

```sh
git add -- path/to/file1 path/to/file2 && git commit -m "type(scope): subject"
```

Shell formatting rules:
- Use `git add -- <paths>` (handles added, modified, and deleted files cleanly).
- For mixed hunks in one file, use `git add -p -- <file> && git commit -m "..."`.
- Quote paths that contain spaces or shell metacharacters.
- Avoid unescaped double quotes inside `-m "..."`.

### 6. Self-Check Before Answering

Verify before sending the response:
- Every changed/untracked file from `git status` is either covered in a commit step or explicitly listed in Preflight Warnings.
- No file appears in two steps unless intentionally split with `git add -p`.
- Every commit message is English, 1 line, ≤ 72 characters, imperative, and has no trailing period.
- No mutating Git command was executed.
