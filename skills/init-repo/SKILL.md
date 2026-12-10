---
name: init-repo
description: >-
  Initializes an existing Git repository with a minimal baseline of standard
  files (README.md, MIT LICENSE, .github/dependabot.yml, .github/stale.yml,
  .github/CODEOWNERS, and .gitignore) without overwriting existing files or
  mutating Git state. Use when the user asks to initialize a new or empty
  Git repository with standard baseline files.
---

# Initialize Repository Baseline

Populate an existing Git repository with the minimal baseline files: `README.md`, `LICENSE` (MIT by default), `.github/dependabot.yml`, `.github/stale.yml`, `.github/CODEOWNERS`, and `.gitignore`.

## Strict Safety & Scope Rules

- **Require an existing Git repository:** Verify `.git` exists (e.g., `git rev-parse --is-inside-work-tree`). If the directory is not a Git repository, stop and tell the user to run `git init` first.
- **Never overwrite existing files:** Before creating any file, check whether it already exists. Skip existing files and report them in the summary.
- **Minimal scope:** Create only the 6 baseline files listed above (do not create `AGENTS.md`, `VERSION`, `CHANGELOG.md`, or source files unless explicitly requested).
- **Never mutate Git state:** Never run `git init`, `git add`, `git commit`, `git branch`, or `git push`.

## Procedure

### 1. Inspect Repository & Resolve Metadata

Run read-only commands to gather repository metadata without hardcoding personal defaults:

```sh
git rev-parse --is-inside-work-tree
git rev-parse --show-toplevel
git remote get-url origin
git config user.name
git symbolic-ref --short HEAD
date +%Y
```

Derive values as follows:
- **`REPO_NAME`:** Repository name from `origin` URL, falling back to the directory basename of the repository root.
- **`GITHUB_OWNER`:** GitHub owner/org parsed from `origin` (supports both `git@github.com:<owner>/<repo>.git` and `https://github.com/<owner>/<repo>.git`). If `origin` is missing or not a GitHub remote, ask the user for the GitHub handle for `.github/CODEOWNERS`.
- **`DEFAULT_BRANCH`:** Current branch name from `git symbolic-ref --short HEAD` (fallback `main`).
- **`AUTHOR`:** Full name from `git config user.name`. If unset or empty, ask the user before writing `LICENSE`.
- **`YEAR`:** Current 4-digit year from `date +%Y`.
- **`DESCRIPTION`:** Use the short description provided by the user if given; otherwise insert a concise placeholder clearly marked for editing.
- **`STACK` (optional):** If the user mentions a language/toolchain (e.g., Go, Nix, Node, Rust, Python), adapt `.gitignore` and `.github/dependabot.yml` accordingly.

If any required value (`GITHUB_OWNER` or `AUTHOR`) cannot be resolved and was not provided by the user, ask a single concise question before creating files.

### 2. Load Canonical Templates

Read [references/templates.md](./references/templates.md) for the exact baseline file templates (`README.md`, MIT `LICENSE`, `.github/dependabot.yml`, `.github/stale.yml`, `.github/CODEOWNERS`, and `.gitignore`).

### 3. Create Missing Baseline Files

For each of the 6 baseline files, create it only if it does not already exist:

1. **`README.md`:** English; includes `# <REPO_NAME>`, MIT license badge (and GitHub last-commit badge when a GitHub `origin` remote is known), short description, and `## License` section linking to `LICENSE`.
2. **`LICENSE`:** Full MIT License text with `<YEAR>` and `<AUTHOR>` (unless the user explicitly requested a different license).
3. **`.github/dependabot.yml`:** Configures `github-actions` with `schedule.interval: "weekly"` (`day: "monday"`, `time: "06:00"`), `cooldown.default-days: 7`, `commit-message` (`prefix: "chore"`, `include: "scope"`), and `labels: ["dependencies"]`. If the user specified a stack (e.g., `gomod`, `npm`, `cargo`, `pip`), add a matching ecosystem block with the same weekly schedule and 7-day cooldown.
4. **`.github/stale.yml`:** Standard stale issue policy (60 days until stale, 7 days until close, `security` exempt, label `wont-fix`).
5. **`.github/CODEOWNERS`:** `* @<GITHUB_OWNER>`.
6. **`.gitignore`:** Minimal OS/editor/secret baseline (`.DS_Store`, `*.swp`, `*.swo`, `*~`, `.env`, `.env.*` excluding `.env.example`) plus relevant stack ignores if the user mentioned a stack (e.g., `.direnv`, `result` for Nix; `node_modules/` for Node; `target/` for Rust).

### 4. Format Output

Write the response in the **user's language**; keep the suggested commit message in **English**:

1. **Created Files:** List all created files (and list any skipped pre-existing files separately).
2. **Helpful Notes:**
   - Briefly note that `.github/stale.yml` targets the legacy Probot Stale app, and mention `actions/stale` (`.github/workflows/stale.yml`) as the modern GitHub Actions alternative if the app is not installed.
   - Mention that `bootstrap-agents-md` can be used as a follow-up once project code/tooling is added.
   - Mention if a placeholder description in `README.md` should be filled in.
3. **Copy-Paste Initial Commit Command** (1-line English Conventional Commit, ≤ 72 chars):
   ```sh
   git add -- <created-files> && git commit -m "chore: initialize repository baseline"
   ```

### 5. Self-Check Before Answering

Verify before responding:
- `.git` was verified before creating files.
- Zero existing files were overwritten.
- No placeholder tokens like `<YEAR>`, `<AUTHOR>`, `<REPO_NAME>`, or `<GITHUB_OWNER>` remain unresolved in created files.
- `.github/dependabot.yml` uses `cooldown.default-days: 7` (never `semver-*-days` for `github-actions`) and is valid YAML.
- Zero mutating Git commands were executed.
