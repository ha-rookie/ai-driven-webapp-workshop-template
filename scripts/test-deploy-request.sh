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
git add public; git commit -qm initial
base="$(git rev-parse HEAD)"
project=workshop-synthetic
marker=.github/pages-deploy-request.json
write_marker() {
  jq -n --arg op "$1" --arg target "$2" --arg project "$3" '{operationId:$op,targetSha:$target,projectName:$project,confirmPublic:true,firstCreate:true}' > "$marker"
}
count=0
expect() {
  local answer="$1"; shift
  if "$@" >"$temp/test-log" 2>&1; then
    [[ "$answer" == pass ]] || { cat "$temp/test-log"; echo "unexpected success"; exit 1; }
  else
    [[ "$answer" == reject ]] || { cat "$temp/test-log"; echo "unexpected failure"; exit 1; }
  fi
  count=$((count+1))
}
push() {
  local before="$1" sha="$2" name="$3" attempt="$4" ref="$5" private="${6:-false}"
  env BEFORE_SHA="$before" GITHUB_SHA="$sha" GITHUB_REF="$ref" GITHUB_EVENT_NAME=push GITHUB_RUN_ATTEMPT="$attempt" PAGES_PROJECT_NAME="$name" REPO_PRIVATE="$private" GITHUB_OUTPUT="$temp/out" bash "$guard"
}
pr() {
  local from="$1" to="$2" latest="$3" name="$4" private="${5:-false}"
  env PR_BASE_SHA="$from" PR_HEAD_SHA="$to" CURRENT_MAIN_SHA="$latest" GITHUB_EVENT_NAME=pull_request PAGES_PROJECT_NAME="$name" REPO_PRIVATE="$private" bash "$guard" pr
}
printf 'normal\n' > public/index.html; git add public; git commit -qm normal
normal="$(git rev-parse HEAD)"
expect pass pr "$base" "$normal" "$base" "" true
git reset --hard -q "$base"
write_marker test-op-001 "$base" "$project"
git add "$marker"; git commit -qm request
head="$(git rev-parse HEAD)"
expect pass push "$base" "$head" "$project" 1 refs/heads/main
expect reject push "$base" "$head" "$project" 2 refs/heads/main
expect reject push "$base" "$head" other-project 1 refs/heads/main
expect reject push 0000000000000000000000000000000000000000 "$head" "$project" 1 refs/heads/main
expect reject push "$base" "$head" "$project" 1 refs/heads/other
expect reject push "$base" "$head" "$project" 1 refs/heads/main true
expect pass pr "$base" "$head" "$base" "$project"
expect reject pr "$base" "$head" "$normal" "$project"
expect reject pr "$normal" "$head" "$normal" "$project"
expect reject pr "$base" "$head" "$base" other-project
expect reject pr "$base" "$head" "$base" ""
expect reject pr "$base" "$head" "$base" "$project" true
write_marker test-op-001 "$head" "$project"
git add "$marker"; git commit -qm replay
replay="$(git rev-parse HEAD)"
expect reject push "$head" "$replay" "$project" 1 refs/heads/main
expect reject pr "$head" "$replay" "$head" "$project"
write_marker test-op-002 "$replay" "$project"
printf 'modified\n' >> public/index.html
git add "$marker" public/index.html; git commit -qm mixed
mixed="$(git rev-parse HEAD)"
expect reject push "$replay" "$mixed" "$project" 1 refs/heads/main
expect reject pr "$replay" "$mixed" "$replay" "$project"
git reset --hard -q "$head"
git rm -q "$marker"; git commit -qm deleted
deleted="$(git rev-parse HEAD)"
expect reject pr "$head" "$deleted" "$head" "$project"
git reset --hard -q "$head"
printf 'not json\n' > "$marker"; git add "$marker"; git commit -qm invalid
invalid="$(git rev-parse HEAD)"
expect reject pr "$head" "$invalid" "$head" "$project"
git reset --hard -q "$head"
write_marker test-op-003 "$head" "$project"
jq '.confirmPublic=false' "$marker" > "$marker.tmp"; mv "$marker.tmp" "$marker"
git add "$marker"; git commit -qm nonpublic
nonpublic="$(git rev-parse HEAD)"
expect reject pr "$head" "$nonpublic" "$head" "$project"
git reset --hard -q "$head"
write_marker test-op-004 "$base" "$project"
git add "$marker"; git commit -qm stale
stale="$(git rev-parse HEAD)"
expect reject pr "$head" "$stale" "$head" "$project"
echo "deployment request local checks: $count/$count"
