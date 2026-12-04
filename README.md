# exradius/.github

The organization's defaults. GitHub uses each file here for every repository of
[exradius](https://github.com/exradius) that has no file of its own by that name.

| Path | What it is |
|---|---|
| `profile/README.md` | The organization's page |
| `SECURITY.md`, `CONTRIBUTING.md`, `SUPPORT.md` | The policies every repository links to |
| `.github/ISSUE_TEMPLATE/` | Issue forms: bug report, feature request; no blank issues |
| `.github/pull_request_template.md` | The pull request description |
| `scripts/configure.sh` | The organization's and repositories' settings and rulesets, as code |

What stays in each repository: its `CODEOWNERS`, its workflows (the `ci` check every ruleset
requires, releases) and its `dependabot.yml`.

## Settings

The settings are applied by `scripts/configure.sh`, not changed in the web UI: a change goes
into the script through a pull request, then the script runs.

```bash
gh auth refresh -h github.com -s admin:org   # once
scripts/configure.sh                         # the organization and every repository
scripts/configure.sh exradius                # one repository, after creating or moving it
```

One setting has no API and is set once in the organization's settings page: **Authentication
security**, require two-factor authentication.
