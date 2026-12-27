# Cloudflare Pages 設定・配信（無料枠・静的Web）

GitHub Actions から Wrangler を用い、人は配信操作を行いません。Run workflow、Re-run jobs、Wrangler CLI、Cloudflare Dashboard配信を人に依頼しません。通常の push / PR は Static CI のみです。明示的な配信依頼マーカーが、承認後に main へマージされた場合だけ配信処理を実行します。テンプレートにはマーカー自体を含めません。

## 人が初回のみ準備するもの
1. GitHub テンプレートから自分のリポジトリを作成（既定ブランチ main）。
2. Cloudflare ダッシュボードで自分の Account ID と API Token（対象アカウント限定・Account > Cloudflare Pages > Edit）を準備。
3. GitHub Settings > Secrets and variables > Actions:
   - Secrets: CLOUDFLARE_API_TOKEN / CLOUDFLARE_ACCOUNT_ID
   - Variables: PAGES_PROJECT_NAME（自分専用の新規 Direct Upload プロジェクト名）
   - トークン・アカウントIDをコードやAIチャットに貼らない。

## AIによる配信
- AIは通常の変更をPR→CI→固定HEAD承認→main反映まで完了し、配信対象main SHA、プロジェクト、公開範囲、初回作成有無を示して本人の個別配信承認を得る。
- 承認後、AIが次のファイルだけを変更するPRを作成し、固定HEAD承認を得て main にマージする。他ファイル同時変更は禁止。
- ファイル名: .github/pages-deploy-request.json（初回は新規、以後は置換）。
  {"operationId":"release-20270101-001","targetSha":"承認済みの40桁main SHA","projectName":"変数と同一の専用プロジェクト名","confirmPublic":true,"firstCreate":true}
- 初回だけ firstCreate=true。以後 false。毎回新規 operationId を採番。mainが変化したら旧依頼をマージせず再承認。
- ワークフローは push の直前SHA・実変更ファイル・操作ID履歴・projectName・公開確認・GitHubのマージ済みPR証跡・Static CI を検証し、成功後のみ認証情報を使用する。
- 配信対象は public/ のみ。配信対象SHAはマーカーのみを追加したmainのマージSHAであり、承認済みtargetShaの静的ファイルと同一。release.txtにこのマージSHAを出力し、HTTP 200・固定HTMLマーカー workshop-app-ready・SHA一致を検証。
- 失敗時は自動再配信しない。AIがActions・Cloudflareの証跡を確認し、同じActionのRe-runは禁止。再配信が必要なら新規の個別承認と操作IDで作成し直す。初回作成済みなら firstCreate=false。
- AIはGitHub Actionsの実行結果、URL、承認対象SHAと配信SHAを報告。本人は初回のHello Worldと最終画面を確認する。
- 公開フォルダに機密・実データを置かない。API/DB/認証/独自ドメイン/課金は今回の対象外。

マーカー専用のPR・SHA・操作IDは技術的に検証します。人とAIが同じGitHubアカウントで操作する場合、承認者と実行者の識別をこのWorkflowだけで強制することはできないため、AGENTS.mdの役割分担・承認記録を維持します。

参考: [Direct Upload CI](https://developers.cloudflare.com/pages/how-to/use-direct-upload-with-continuous-integration/) / [Wrangler Pages](https://developers.cloudflare.com/workers/wrangler/commands/pages/) / [Pages Limits](https://developers.cloudflare.com/pages/platform/limits/)
