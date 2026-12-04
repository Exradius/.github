#!/usr/bin/env bash
# The organization's settings, applied with the GitHub API. Every step sets a whole state, so
# running it again after a change here is how a setting changes; a setting changed in the web
# UI is overwritten by the next run.
#
#   gh auth refresh -h github.com -s admin:org   # once: the organization and its team need it
#   scripts/configure.sh                         # the organization and every repository below
#   scripts/configure.sh exradius bridges        # only these repositories
#
# What it sets:
#   organization  members read every repository, create none; Actions defaults as below for
#                 repositories created later; the team "maintainers"
#   repository    squash merge only, branches deleted after merge, no wiki or projects,
#                 Dependabot alerts and security updates, secret scanning with push
#                 protection, private vulnerability reporting, Actions pinned to commit SHAs
#                 with a read-only token by default; the team "maintainers" may maintain it
#   ruleset main  no direct push, deletion or force push to the default branch; a pull
#                 request with resolved threads; the check "ci" where the repository has CI
#   ruleset tags  release tags (v1.2.3, jira-v1.2.3) cannot be moved or deleted
set -euo pipefail

org=exradius
team=maintainers
# The repositories, and the check each one's ruleset requires (none for .github: no CI there).
all_repos=(exradius bridges skills terraform .github)
required_check() {
  case $1 in
    exradius | bridges | skills | terraform) echo ci ;;
    .github) echo "" ;;
    *) return 1 ;;
  esac
}
# A pull request needs this many approvals. 0 while one person maintains Exradius: GitHub
# does not let the author approve their own pull request. Raise it with a second maintainer.
approvals=0
# The GitHub Actions app: only a workflow run may report the required check.
actions_app=15368

if [[ $# -gt 0 ]]; then repos=("$@"); else repos=("${all_repos[@]}"); fi

api() { gh api -H "X-GitHub-Api-Version: 2022-11-28" "$@"; }

configure_org() {
  echo "organization $org"
  api -X PATCH "orgs/$org" --input - >/dev/null <<EOF
{
  "default_repository_permission": "read",
  "members_can_create_repositories": false,
  "members_can_create_public_repositories": false,
  "members_can_create_private_repositories": false,
  "members_can_fork_private_repositories": false
}
EOF
  api -X PUT "orgs/$org/actions/permissions" --input - >/dev/null <<EOF
{"enabled_repositories": "all", "allowed_actions": "all", "sha_pinning_required": true}
EOF
  api -X PUT "orgs/$org/actions/permissions/workflow" --input - >/dev/null <<EOF
{"default_workflow_permissions": "read", "can_approve_pull_request_reviews": false}
EOF
  if ! api "orgs/$org/teams/$team" >/dev/null 2>&1; then
    api -X POST "orgs/$org/teams" -f name="$team" -f privacy=closed \
      -f description="Review and merge in every Exradius repository" >/dev/null
    echo "  created team $team"
  fi
}

configure_repo() {
  local repo=$1 check
  check=$(required_check "$repo")
  echo "repository $org/$repo"

  api -X PATCH "repos/$org/$repo" --input - >/dev/null <<EOF
{
  "has_wiki": false,
  "has_projects": false,
  "allow_squash_merge": true,
  "allow_merge_commit": false,
  "allow_rebase_merge": false,
  "allow_auto_merge": true,
  "allow_update_branch": true,
  "delete_branch_on_merge": true,
  "squash_merge_commit_title": "PR_TITLE",
  "squash_merge_commit_message": "PR_BODY",
  "security_and_analysis": {
    "secret_scanning": {"status": "enabled"},
    "secret_scanning_push_protection": {"status": "enabled"}
  }
}
EOF
  api -X PUT "repos/$org/$repo/vulnerability-alerts" >/dev/null
  api -X PUT "repos/$org/$repo/automated-security-fixes" >/dev/null
  api -X PUT "repos/$org/$repo/private-vulnerability-reporting" >/dev/null

  api -X PUT "repos/$org/$repo/actions/permissions" --input - >/dev/null <<EOF
{"enabled": true, "allowed_actions": "all", "sha_pinning_required": true}
EOF
  api -X PUT "repos/$org/$repo/actions/permissions/workflow" --input - >/dev/null <<EOF
{"default_workflow_permissions": "read", "can_approve_pull_request_reviews": false}
EOF

  api -X PUT "orgs/$org/teams/$team/repos/$org/$repo" -f permission=maintain >/dev/null

  local required=""
  if [[ -n $check ]]; then
    required=',
    {"type": "required_status_checks", "parameters": {
      "strict_required_status_checks_policy": true,
      "do_not_enforce_on_create": false,
      "required_status_checks": [{"context": "'"$check"'", "integration_id": '"$actions_app"'}]
    }}'
  fi
  ruleset "$repo" main <<EOF
{
  "name": "main",
  "target": "branch",
  "enforcement": "active",
  "conditions": {"ref_name": {"include": ["~DEFAULT_BRANCH"], "exclude": []}},
  "rules": [
    {"type": "deletion"},
    {"type": "non_fast_forward"},
    {"type": "required_linear_history"},
    {"type": "pull_request", "parameters": {
      "required_approving_review_count": $approvals,
      "dismiss_stale_reviews_on_push": true,
      "require_code_owner_review": false,
      "require_last_push_approval": false,
      "required_review_thread_resolution": true,
      "allowed_merge_methods": ["squash"]
    }}$required
  ]
}
EOF
  ruleset "$repo" tags <<EOF
{
  "name": "tags",
  "target": "tag",
  "enforcement": "active",
  "conditions": {"ref_name": {"include": ["refs/tags/v*", "refs/tags/*-v*"], "exclude": []}},
  "rules": [
    {"type": "deletion"},
    {"type": "non_fast_forward"},
    {"type": "update"}
  ]
}
EOF
}

# Creates the repository's ruleset called $2 from stdin, or replaces the one there.
ruleset() {
  local repo=$1 name=$2 id
  id=$(api "repos/$org/$repo/rulesets" --jq ".[] | select(.name == \"$name\") | .id")
  if [[ -n $id ]]; then
    api -X PUT "repos/$org/$repo/rulesets/$id" --input - >/dev/null
  else
    api -X POST "repos/$org/$repo/rulesets" --input - >/dev/null
  fi
  echo "  ruleset $name"
}

[[ $# -gt 0 ]] || configure_org
for repo in "${repos[@]}"; do
  required_check "$repo" >/dev/null || { echo "unknown repository $repo: add it to required_check" >&2; exit 2; }
  configure_repo "$repo"
done
