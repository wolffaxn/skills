---
name: prepare-release
description: >-
  Prepares a software release by inspecting Git history since the last tag,
  proposing or validating a SemVer target version, updating CHANGELOG.md
  (Keep a Changelog with compare links) and project version files, and
  outputting copy-pasteable Git branch, commit, and annotated tag commands
  without mutating Git state. Use when the user asks to prepare a release,
  bump a version, create or update a changelog, or plan release tagging.
---

# Prepare Release

Prepare a clean, consistent release by updating `CHANGELOG.md` and project version files, running release preflight checks, and providing ready-to-run Git commands for branching, committing, and annotated tagging.

## Strict Git Boundary

- You may create or edit release-related files (`CHANGELOG.md`, detected version files, and `AGENTS.md` when documenting a newly added `CHANGELOG.md`).
- **Never** execute state-mutating Git commands (`git checkout`, `git switch`, `git branch`, `git add`, `git commit`, `git tag`, `git push`, `git reset`, `git restore`, etc.). The user always executes Git operations themselves.

## Procedure

### 1. Inspect Repository & Release Context

Run read-only Git and environment checks:

```sh
git status --porcelain=v1 -uall -b
git tag --sort=-v:refname | head -n 10
git remote get-url origin
date +%Y-%m-%d
```

- Identify the latest existing release tag (`<prev-tag>`) and detect the repository's tag prefix convention (default `v`, e.g., `v0.2.0`; match existing tags if no `v` prefix is used).
- Inspect commits since `<prev-tag>`:
  ```sh
  git log --format="%h %ad %s" --date=short <prev-tag>..HEAD
  ```
  (If no tags exist yet, inspect the full `git log --format="%h %ad %s" --date=short`.)
- If uncommitted changes exist, inspect `git diff --stat` so you know whether current working-tree changes belong to the upcoming release.
- Detect version files in the repository (e.g., `VERSION`, `package.json`, `Cargo.toml`, `pyproject.toml`, `Chart.yaml`, `pom.xml`, `build.gradle*`).
- Read existing `CHANGELOG.md` (if present) and `AGENTS.md` (if present, for project conventions and verification commands).

### 2. Run Preflight Checks

Check the following before editing any file:

1. **Tag collision:** If the target tag (`v<version>` or `<version>`) already exists in `git tag`, **stop immediately** and warn the user. Never prepare a duplicate release for an existing tag.
2. **Immutable tagged history:** Never silently modify entries under a `CHANGELOG.md` section whose version already exists as a Git tag. If unreleased changes were previously added under an already-tagged section, flag this and move them into the new version section.
3. **Uncommitted changes:** If `git status` is dirty, note what is uncommitted and clarify (or confirm) whether those changes should be included in the release changelog.
4. **Version file alignment:** If multiple version files exist or their current versions disagree, list all detected files and confirm which ones should be updated before writing.
5. **Branch & verification readiness:** Note if `HEAD` is on `main`/`master` rather than `release/<version>`, and surface any project test, lint, or build checks (e.g., from `AGENTS.md`) that should pass before tagging.

### 3. Resolve Target Version & Release Date

- **Version:**
  - If the user provided a target version, validate that it follows SemVer and does not collide with an existing tag.
  - If the user did not specify a version, propose a SemVer bump based on commits since `<prev-tag>`:
    - Breaking change (`!:` or `BREAKING CHANGE`) → Major (or Minor while `0.y.z`)
    - `feat` → Minor
    - `fix`, `perf`, `refactor`, `chore`, `ci`, `docs`, `build` → Patch
  - Ask the user to confirm the proposed version (and any ambiguous version files) before modifying files.
- **Release date:**
  - Default to today's date (`YYYY-MM-DD`).
  - Honor an explicit target date (e.g., tomorrow's date) or `Unreleased` if requested by the user.

### 4. Update `CHANGELOG.md`

- Write `CHANGELOG.md` in **English** using [Keep a Changelog 1.1.0](https://keepachangelog.com/en/1.1.0/) and [Semantic Versioning 2.0.0](https://semver.org/spec/v2.0.0.html).
- If `CHANGELOG.md` does not exist yet, create it with the standard header. If earlier untagged commits should be documented as a baseline, summarize them clearly (marking never-released baselines as `Unreleased`).
- Insert the new release heading at the top (below `## [Unreleased]` if one is maintained):
  ```markdown
  ## [<version>] - <YYYY-MM-DD>
  ```
- Group entries strictly into non-empty standard sections in this order:
  `Added`, `Changed`, `Deprecated`, `Removed`, `Fixed`, `Security`.
- Summarize meaningful changes clearly; omit noisy merge commits or intermediate fixups.
- **Compare links** (at the bottom of `CHANGELOG.md`, when a Git remote is configured):
  - Normalize SSH (`git@host:owner/repo.git`) or HTTPS (`https://host/owner/repo.git`) remotes into `https://host/owner/repo`.
  - When a previous tagged release `<prev-tag>` exists:
    ```markdown
    [<version>]: https://host/owner/repo/compare/<prev-tag>...<new-tag>
    ```
  - For the first tagged release (no prior tag):
    ```markdown
    [<version>]: https://host/owner/repo/releases/tag/<new-tag>
    ```
  - Do **not** generate compare links for sections explicitly marked `Unreleased` or never tagged.
  - If an `## [Unreleased]` section is kept, maintain `[Unreleased]: https://host/owner/repo/compare/<new-tag>...HEAD`.

### 5. Update Version Files & Sync Docs

- Update all confirmed version files to `<version>` (matching each file's existing format, typically without a leading `v`).
- Never hand-edit generated lockfiles (e.g., `flake.lock`, `package-lock.json`, `Cargo.lock`); mention the appropriate tool command if a lockfile refresh is needed.
- If `CHANGELOG.md` was newly created and `AGENTS.md` documents repository files, add `CHANGELOG.md` to `AGENTS.md`.

### 6. Format Output & Copy-Paste Git Commands

Write explanations, summaries, and warnings in the **user's language**; keep commit and tag messages strictly in **English**.

Include:
1. **Preflight Notes / Warnings** (only when applicable, plus a brief reminder of project checks before tagging).
2. **Summary of Changes** (updated files, target version, release date).
3. **Ready-to-Run Git Commands** (adjust tag prefix if the repo does not use `v`):
   - **Create release branch** *(include when not already on `release/<version>`)*:
     ```sh
     git checkout -b release/<version>
     ```
   - **Commit release files** *(1-line English Conventional Commit, ≤ 72 chars)*:
     ```sh
     git add -- <modified-release-files> && git commit -m "chore(release): prepare v<version>"
     ```
   - **Tag and push after CI passes and the release PR is merged**:
     ```sh
     git tag -a v<version> -m "Release v<version>" && git push origin v<version>
     ```

### 7. Self-Check Before Answering

Verify before replying:
- The target tag does not already exist in `git tag`.
- No already-tagged `CHANGELOG.md` section was silently modified.
- `<version>` is consistent across `CHANGELOG.md` and all updated version files.
- All compare links use normalized HTTPS URLs and only reference real tags.
- Zero mutating Git commands were executed.
