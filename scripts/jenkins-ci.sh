#!/usr/bin/env bash
set -euo pipefail

maven_args=(--batch-mode --no-transfer-progress --file pom.xml test)
if [[ -n ${MAVEN_LOCAL_REPO:-} ]]; then
    maven_args+=("-Dmaven.repo.local=$MAVEN_LOCAL_REPO")
fi
mvn "${maven_args[@]}"

if [[ ${LAB4_CREATE_PR:-0} != 1 ]]; then
    printf '%s\n' 'GitHub PR creation is disabled for this build.'
    exit 0
fi

repository=${1:?Pass the GitHub repository in owner/name format}
commit=${GIT_COMMIT:?Jenkins must provide the checked-out commit}
export GH_PROMPT_DISABLED=1

remote_head=$(gh api "repos/$repository/git/ref/heads/dev" --jq '.object.sha')
if [[ $remote_head != "$commit" ]]; then
    printf '%s\n' 'The dev branch advanced during the build. Its new commit will be tested by the next poll.'
    exit 0
fi

ahead=$(gh api "repos/$repository/compare/main...$commit" --jq '.ahead_by')
if [[ $ahead -eq 0 ]]; then
    printf '%s\n' 'dev has no commits to propose against main.'
    exit 0
fi

open_pr=$(gh pr list --repo "$repository" --base main --head dev --state open --json url --jq '.[0].url // empty')
if [[ -n $open_pr ]]; then
    printf 'Open pull request already exists: %s\n' "$open_pr"
    exit 0
fi

gh pr create --repo "$repository" --base main --head dev \
    --title 'Auto PR from Jenkins: dev to main' \
    --body "Jenkins Poll SCM tested commit $commit with Maven. The JUnit tests passed."
