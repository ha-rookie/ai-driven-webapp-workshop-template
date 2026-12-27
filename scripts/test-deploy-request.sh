#!/usr/bin/env bash
set -euo pipefail
guard="$(cd "$(dirname "$0")" && pwd)/validate-deploy-request.sh"
temp="$(mktemp -d)"
trap 'rm -rf "$temp"' EXIT
cd "$temp"
git init -q -b main
git config user.name Synthetic
git config user.email synthetic@example.invalid
mkdir -p public .github
printf 'dummy\n' > public/index.html
git add public
git commit -qm initial
base="$(git rev-parse HEAD)"
project=workshop-synthetic
marker=.github/pages-deploy-request.json
write_marker() {
  jq -n --arg op "$1" --arg target "$2" --arg project "$3"     '{operationId:$op,targetSha:$target,projectName:$project,confirmPublic:true,firstCreate:true}' > "$marker"
}
write_marker test-op-001 "$base" "$project"
git add "$marker"; git commit -qm request
head="$(git rev-parse HEAD)"
check() {
  local expect="$1" before="$2" sha="$3" name="$4" attempt="$5" ref="$6"
  if env BEFORE_SHA="$before" GITHUB_SHA="$sha" GITHUB_REF="$ref" GITHUB_EVENT_NAME=push GITHUB_RUN_ATTEMPT="$attempt" PAGES_PROJECT_NAME="$name" GITHUB_OUTPUT="$temp/out" bash "$guard" >/dev/null 2>&1; then
    [[ "$expect" == pass ]] || { echo "unexpected success"; exit 1; }
  else
    [[ "$expect" == reject ]] || { echo "unexpected failure"; exit 1; }
  fi
}
check pass "$base" "$head" "$project" 1 refs/heads/main
check reject "$base" "$head" "$project" 2 refs/heads/main
check reject "$base" "$head" other-project 1 refs/heads/main
check reject 0000000000000000000000000000000000000000 "$head" "$project" 1 refs/heads/main
check reject "$base" "$head" "$project" 1 refs/heads/other
write_marker test-op-001 "$head" "$project"
git add "$marker"; git commit -qm replay
replay="$(git rev-parse HEAD)"
check reject "$head" "$replay" "$project" 1 refs/heads/main
write_marker test-op-002 "$replay" "$project"
printf 'modified\n' >> public/index.html
git add "$marker" public/index.html; git commit -qm mixed
mixed="$(git rev-parse HEAD)"
check reject "$replay" "$mixed" "$project" 1 refs/heads/main
echo "deployment request local checks: 7/7"
