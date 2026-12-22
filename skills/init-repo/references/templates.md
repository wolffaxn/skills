# Baseline Templates for `init-repo`

Replace angle-bracket placeholders (`<REPO_NAME>`, `<GITHUB_OWNER>`, `<DEFAULT_BRANCH>`, `<DESCRIPTION>`, `<YEAR>`, `<AUTHOR>`) before writing files.

---

## `README.md`

When a GitHub remote (`<GITHUB_OWNER>/<REPO_NAME>`) is available:

```markdown
# <REPO_NAME>

[![MIT licensed](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![GitHub last commit (branch)](https://img.shields.io/github/last-commit/<GITHUB_OWNER>/<REPO_NAME>/<DEFAULT_BRANCH>.svg)](https://github.com/<GITHUB_OWNER>/<REPO_NAME>)

<DESCRIPTION>

## License

This project is licensed under the terms of the [MIT license](LICENSE).
```

When no GitHub remote is configured yet, omit the `GitHub last commit` badge.

---

## `LICENSE` (MIT)

```text
MIT License

Copyright (c) <YEAR> <AUTHOR>

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

## `.github/dependabot.yml` (conditional)

Create only when matching workflow files (`.github/workflows/*.yml`, `.github/workflows/*.yaml`, `action.yml`, `action.yaml`) or stack manifest files already exist in the repository; otherwise Dependabot fails with `dependency_file_not_found`. Include only ecosystems whose files exist.

```yaml
# set update schedule for github actions

version: 2
updates:
  # enable version updates for github actions
  - package-ecosystem: "github-actions"
    # look for github actions in the root directory
    directory: "/"
    # check for updates weekly
    schedule:
      interval: "weekly"
      day: "monday"
      time: "06:00"
    # wait 7 days after release before opening version update PRs
    cooldown:
      default-days: 7
    commit-message:
      include: "scope"
      prefix: "chore"
    labels:
      - "dependencies"
```

---

## `.github/stale.yml`

```yaml
# Number of days of inactivity before an issue becomes stale
daysUntilStale: 60
# Number of days of inactivity before a stale issue is closed
daysUntilClose: 7
# Issues with these labels will never be considered stale
exemptLabels:
  - security
# Label to use when marking an issue as stale
staleLabel: wont-fix
# Comment to post when marking an issue as stale. Set to `false` to disable
markComment: >
  This issue has been automatically marked as stale because it has not had
  recent activity. It will be closed if no further activity occurs. Thank you
  for your contributions.
# Comment to post when closing a stale issue. Set to `false` to disable
closeComment: false
```

---

## `.github/CODEOWNERS`

```text
* @<GITHUB_OWNER>
```

---

## `.gitignore`

Base template (append concise stack-specific entries only when the user names a stack):

```gitignore
# OS & editors
.DS_Store
*.swp
*.swo
*~

# Local environment & secrets
.env
.env.*
!.env.example
```
