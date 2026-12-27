#!/usr/bin/env bash
set -euo pipefail
marker=.github/pages-deploy-request.json
[[ "${GITHUB_RUN_ATTEMPT:-0}" == 1 ]] || { echo "::error::再実行は承認済み新規操作IDが必要です。"; exit 1; }
[[ "$GITHUB_REF" == refs/heads/main && "$GITHUB_EVENT_NAME" == push ]]
[[ "$BEFORE_SHA" =~ ^[a-f0-9]{40}$ && "$BEFORE_SHA" != 0000000000000000000000000000000000000000 ]]
[[ "$GITHUB_SHA" =~ ^[a-f0-9]{40}$ ]]
[[ "$(git diff --name-only "$BEFORE_SHA" "$GITHUB_SHA")" == "$marker" ]]
[[ "$PAGES_PROJECT_NAME" =~ ^[a-z0-9][a-z0-9-]{0,57}[a-z0-9]$ ]]
jq -e --arg before "$BEFORE_SHA" --arg project "$PAGES_PROJECT_NAME" '
 type=="object" and (keys|sort)==(["operationId","targetSha","projectName","confirmPublic","firstCreate"]|sort)
 and .targetSha==$before and .projectName==$project and .confirmPublic==true
 and (.firstCreate|type)=="boolean" and (.operationId|type)=="string"
 and (.operationId|test("^[A-Za-z0-9][A-Za-z0-9._-]{5,99}$"))
' "$marker" >/dev/null
operation="$(jq -r .operationId "$marker")"
# Fail closed if a previous marker in the pushed branch already used this ID.
while IFS= read -r revision; do
  [[ -n "$revision" ]] || continue
  if git cat-file -e "$revision:$marker" 2>/dev/null; then
    previous="$(git show "$revision:$marker" | jq -er .operationId)"
    [[ "$previous" != "$operation" ]] || { echo "::error::操作ID再利用禁止"; exit 1; }
  fi
done < <(git log --format=%H "$BEFORE_SHA" -- "$marker")
printf 'first_create=%s\noperation=%s\n' "$(jq -r .firstCreate "$marker")" "$operation" >> "$GITHUB_OUTPUT"
