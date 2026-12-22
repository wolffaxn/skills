---
name: harden-github-actions
description: >-
  Hardens GitHub Actions workflows, local composite actions, and Dependabot
  configuration by pinning third-party actions to verified 40-character commit
  SHAs, enforcing least-privilege permissions, configuring a 7-day Dependabot
  cooldown with a weekly schedule, and reporting workflow security risks
  without mutating Git state. Use when the user asks to pin GitHub Actions to
  commit SHAs, audit or harden workflows, or configure Dependabot cooldown.
---

# Harden GitHub Actions

Harden GitHub Actions CI/CD configurations against supply-chain and permission risks across workflows, local composite actions, and `.github/dependabot.yml`.

## Strict Safety Rules

- **Never fabricate commit SHAs:** Every 40-character commit SHA must be resolved live from the upstream Git remote (e.g., via `git ls-remote`). If network access is unavailable or a repository cannot be queried, stop and report which actions could not be resolved.
- **Never mutate Git state:** Do not run `git add`, `git commit`, `git push`, or other state-mutating Git commands.
- **Preserve workflow behavior:** Do not rewrite complex shell logic or business steps; report structural security risks as audit warnings instead.

## Procedure

### 1. Discover Files & Inventory Actions

Locate and read all relevant files:

- `.github/workflows/*.yml` and `.github/workflows/*.yaml`
- `.github/actions/**/action.yml` and `.github/actions/**/action.yaml`
- `.github/dependabot.yml` (if present)

Extract every `uses:` reference:
- **Local actions (`./...`):** Skip SHA pinning (versioned with the repository).
- **Docker actions (`docker://...`):** Do not rewrite automatically; flag unpinned tags (e.g., `:latest` or without `@sha256:...`) in the audit warnings.
- **Third-party GitHub actions (`owner/repo@ref` or `owner/repo/path@ref`):** Collect unique `owner/repo` repositories to resolve.

### 2. Resolve & Pin Action Commit SHAs

For each unique `owner/repo`, resolve refs via:

```sh
git ls-remote --tags --heads https://github.com/<owner>/<repo>.git
```

Resolution rules:
1. **Annotated tags:** If both `refs/tags/<tag>` and `refs/tags/<tag>^{}` appear, always use the peeled commit SHA from `refs/tags/<tag>^{}` (never the tag object SHA).
2. **Existing versioned tag (e.g., `@v7` or `@v7.0`):** Pin to the latest patch/minor tag within the **same major version** (e.g., `3d3c42e5... # v7.0.1`). Do not silently jump to a newer major version; mention if a newer major release exists.
3. **Mutable branch ref (e.g., `@main`, `@master`):** Pin to the latest **stable release tag** (excluding pre-releases like `-alpha`, `-beta`, `-rc`) and add `# <tag>` (e.g., `# v23`). If the repository has no release tags at all, pin to the branch `HEAD` commit SHA and comment `# main (YYYY-MM-DD)`.
4. **Already pinned to a 40-char SHA:** Keep the existing SHA unless the user explicitly asked to update versions; ensure a `# <version-tag>` trailing comment is present when identifiable so Dependabot can track it.
5. **Reusable workflows (`owner/repo/.github/workflows/file.yml@ref`):** Apply the same SHA-pinning rules.

Format every pinned action cleanly:

```yaml
uses: owner/repo@<40-char-commit-sha> # <tag>
```

### 3. Enforce Least-Privilege `permissions:`

Inspect every workflow under `.github/workflows/`:

- Set explicit top-level `permissions: {}` (or `permissions: { contents: read }` when all jobs only read the repository).
- Declare only the minimal required permissions on each job:
  - Read-only CI/test jobs: `contents: read` (if top-level is `{}`).
  - PR-creating automation (e.g., `update-flake-lock`, release bots): `contents: write` and `pull-requests: write` on that specific job only.
  - Flag overly broad permissions (`write-all`, or top-level write grants shared across unrelated jobs).
- If a workflow creates pull requests using `GITHUB_TOKEN`, remind the user that GitHub repository setting **Settings → Actions → General → Workflow permissions → "Allow GitHub Actions to create and approve pull requests"** must be enabled.

### 4. Harden or Create `.github/dependabot.yml`

Check `.github/dependabot.yml`:

- **If it exists:** Preserve all existing package ecosystems and custom settings. Ensure a `github-actions` entry exists and has:
  - `cooldown.default-days: 7` (if an existing `default-days` is already `> 7`, keep the stricter value; **never** use `semver-major-days`, `semver-minor-days`, or `semver-patch-days` on `github-actions`, as Dependabot does not support them for this ecosystem).
  - `schedule.interval: "weekly"` aligned with the 7-day cooldown.
- **If it does not exist:** Create `.github/dependabot.yml` for `github-actions`:
  ```yaml
  version: 2
  updates:
    - package-ecosystem: "github-actions"
      directory: "/"
      schedule:
        interval: "weekly"
      cooldown:
        default-days: 7
      open-pull-requests-limit: 3
      groups:
        github-actions:
          patterns:
            - "*"
          update-types:
            - "minor"
            - "patch"
      commit-message:
        prefix: "chore(ci)"
      labels:
        - "dependencies"
  ```

### 5. Audit Additional Workflow Security Risks (Report Only)

Check for common workflow vulnerabilities and include a compact **Security Audit Notes** block **only** when findings exist (do not silently rewrite complex job logic):

- **Script injection:** Untrusted expressions (`${{ github.event.issue.title }}`, `${{ github.event.pull_request.title }}`, `${{ github.event.comment.body }}`, `${{ github.head_ref }}`, etc.) interpolated directly inside `run:` blocks instead of passed through `env:`.
- **Unsafe `pull_request_target`:** Workflows triggered on `pull_request_target` that check out untrusted PR head code.
- **Token persistence:** `actions/checkout` in read-only jobs without `with: { persist-credentials: false }` (do not blindly add this to jobs that push Git commits or tags).
- **Unpinned `docker://` references:** Container actions or job containers referenced by mutable tags instead of `@sha256:` digests.

### 6. Format Output

Write the summary in the **user's language**; keep commit messages in **English**:

1. **Pinned Actions Table:** Markdown table listing `Action`, `Pinned Commit SHA`, and `Release Tag`.
2. **Permissions & Dependabot Summary:** Concise bullet list of changes applied to `permissions:` and `.github/dependabot.yml`.
3. **Security Audit Notes:** Compact list of any additional findings from Step 5 (omit if none).
4. **Suggested Commit Message:** 1-line English Conventional Commit (≤ 72 chars), e.g.:
   `ci(security): pin GitHub Actions to commit SHAs and harden workflows`

### 7. Self-Check Before Answering

Verify before responding:
- Every pinned SHA is 40 lowercase hex characters obtained directly from `git ls-remote` in this session (and peeled via `^{}` for annotated tags).
- No third-party `uses:` in workflows or local composite actions remains on a mutable tag or branch (unless explicitly reported as unresolvable).
- Every workflow has explicit minimal `permissions:`.
- `.github/dependabot.yml` uses `cooldown.default-days` (not `semver-*-days`) for `github-actions` and is valid YAML.
- Zero mutating Git commands were executed.
