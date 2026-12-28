#!/usr/bin/env bash
set -euo pipefail
marker=.github/pages-deploy-request.json
fail() { echo "::error::$*"; exit 1; }
sha_ok() { [[ "$1" =~ ^[a-f0-9]{40}$ && "$1" != 0000000000000000000000000000000000000000 ]]; }
mode="${1:-push}"
case "$mode" in
  pr)
    [[ "${GITHUB_EVENT_NAME:-}" == pull_request ]] || fail "PR検証はpull_request限定"
    sha_ok "${PR_BASE_SHA:-}" && sha_ok "${PR_HEAD_SHA:-}" || fail "PR base/head SHA不正"
    base="$PR_BASE_SHA"; head="$PR_HEAD_SHA"
    mb="$(git merge-base "$base" "$head")" || fail "PR共通祖先が不明"
    if git diff --quiet "$mb" "$head" -- "$marker"; then
      echo "通常PR: 配信マーカー変更なし"; exit 0
    fi
    sha_ok "${CURRENT_MAIN_SHA:-}" && [[ "$base" == "$CURRENT_MAIN_SHA" ]] || fail "最新mainとPR baseが不一致"
    [[ "$mb" == "$base" ]] || fail "PR headが最新baseを含まない"
    [[ "${REPO_PRIVATE:-}" == false ]] || fail "公開可能な演習repo以外は配信不可"
    ;;
  push)
    [[ "${GITHUB_RUN_ATTEMPT:-0}" == 1 ]] || fail "再実行は承認済み新規操作IDが必要"
    [[ "${GITHUB_REF:-}" == refs/heads/main && "${GITHUB_EVENT_NAME:-}" == push ]] || fail "main push限定"
    sha_ok "${BEFORE_SHA:-}" && sha_ok "${GITHUB_SHA:-}" || fail "push SHA不正"
    [[ "${REPO_PRIVATE:-}" == false ]] || fail "公開可能な演習repo以外は配信不可"
    base="$BEFORE_SHA"; head="$GITHUB_SHA"
    git merge-base --is-ancestor "$base" "$head" || fail "main直前SHAが祖先ではない"
    ;;
  *) fail "検証mode不正";;
esac
[[ "$(git diff --name-only "$base" "$head")" == "$marker" ]] || fail "マーカーだけの差分が必要"
[[ "${PAGES_PROJECT_NAME:-}" =~ ^[a-z0-9][a-z0-9-]{0,57}[a-z0-9]$ ]] || fail "PAGES_PROJECT_NAME未設定または不正"
# Worktreeではなく検査対象のcommitから取得。削除・シンボリックリンクを拒否。
[[ "$(git ls-tree "$head" -- "$marker" | awk '{print $1}')" == 100644 ]] || fail "マーカーが通常ファイルではない"
request="$(git show "$head:$marker")" || fail "マーカーが存在しない"
jq -e --arg before "$base" --arg project "$PAGES_PROJECT_NAME" '
 type=="object" and (keys|sort)==(["operationId","targetSha","projectName","confirmPublic","firstCreate"]|sort)
 and .targetSha==$before and .projectName==$project and .confirmPublic==true
 and (.firstCreate|type)=="boolean" and (.operationId|type)=="string"
 and (.operationId|test("^[A-Za-z0-9][A-Za-z0-9._-]{5,99}$"))
' <<< "$request" >/dev/null || fail "マーカーschema、targetSha、project、公開確認の不一致"
operation="$(jq -r .operationId <<< "$request")"
while IFS= read -r revision; do
  [[ -n "$revision" ]] || continue
  if git cat-file -e "$revision:$marker" 2>/dev/null; then
    previous="$(git show "$revision:$marker" | jq -er .operationId)" || fail "履歴の操作IDを確認できない"
    [[ "$previous" != "$operation" ]] || fail "操作ID再利用禁止"
  fi
done < <(git log --format=%H "$base" -- "$marker")
if [[ "$mode" == push ]]; then
  printf 'first_create=%s\noperation=%s\n' "$(jq -r .firstCreate <<< "$request")" "$operation" >> "$GITHUB_OUTPUT"
fi
echo "配信マーカー検証成功 ($mode)"
