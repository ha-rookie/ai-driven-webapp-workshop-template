# Cloudflare Pages 設定・配信（無料枠・静的Web）

GitHub Actions から Wrangler を用い、人は配信操作を行いません。Run workflow、Re-run jobs、Wrangler CLI、Cloudflare Dashboard配信を人に依頼しません。通常の push / PR は Static CI のみです。明示的な配信依頼マーカーが、承認後に main へマージされた場合だけ配信処理を実行します。テンプレートにはマーカー自体を含めません。

## 初回の準備（Publicでの架空データ演習のみ）
1. GitHubの「Use this template」で自分のリポジトリを作成（main）。全ファイル・.githubがあることを確認。Privateの場合はローカル演習のみ、Secretsを登録せず配信しない。GitHub FreeのPrivate repoではEnvironment Secretsと配信ブランチ制限を使えない。既存の私的repoを公開に変更して回避しない。Public repoの内容と配信されたサイトは誰でも閲覧できる。実データ・機密は置かない。
2. Cloudflareダッシュボードで、対象アカウントのOverviewまたはAccount IDの表示から32桁のAccount IDを取得（Zone IDではない）。API TokensでCreate Custom Tokenを選び、Account > Cloudflare Pages > Edit、Account Resourcesは対象アカウントのみに限定、短い期限を設定して作成。値をコード・AIチャットへ貼らない。
3. GitHub Settings > Environmentsで `workshop-pages` を作成し、Deployment branches and tagsをSelected branches and tags、Branch `main` のみに設定する。ワークフロー起動操作や追加の毎回手動承認を人に依頼しない。固定HEAD/公開承認は従来の会話で行う。
   - このEnvironmentのSecrets: CLOUDFLARE_API_TOKEN / CLOUDFLARE_ACCOUNT_ID。Repository Secretsへ絶対に置かない。同名のrepo Secretsがないことを設定画面で確認する。
   - Settings > Secrets and variables > Actions > Variables（Repository variable）: PAGES_PROJECT_NAME（専用の新規Direct Uploadプロジェクト名、公開可能な名前）。既存projectを無断流用しない。名前が衝突したらAIが候補を提示し、承認を取り直す。
   - コピーでSecrets/Variables/Environment/branch保護は継承されない。利用可能な設定でmainへのPR必須・Static CI必須・直接push禁止を確認（管理者等の迂回は別途残る）。AIが未承認で権限を変えない。
4. 設定できない、課金や支払情報入力・Zero Trust追加が必要と言われる場合は配信を止め、ローカルで検証する。Free枠内の静的Pagesに限定し、Limitsを参照する。上限・費用の実測は別途行う。演習終了後は不要なトークンをCloudflareで失効させ、GitHubのEnvironment Secretを削除する（本人の判断で実施）。

## AIによる配信
- AIは通常の変更をPR→CI→固定HEAD承認→main反映まで完了し、配信対象main SHA、プロジェクト、公開範囲、初回作成有無を示して本人の個別配信承認を得る。
- 承認後、AIが次のファイルだけを変更するPRを作成し、固定HEAD承認を得て main にマージする。他ファイル同時変更は禁止。
- ファイル名: .github/pages-deploy-request.json（初回は新規、以後は置換）。
  {"operationId":"release-20270101-001","targetSha":"承認済みの40桁main SHA","projectName":"変数と同一の専用プロジェクト名","confirmPublic":true,"firstCreate":true}
- 初回だけ firstCreate=true。以後 false。毎回新規 operationId を採番。mainが変化したら旧依頼をマージせず再承認。PR CIでマーカーのschema、最新base、project、操作IDを確認し、固定HEADと最新mainをマージ直前にも照合する。
- ワークフローは push の直前SHA・実変更ファイル・操作ID履歴・projectName・公開確認・GitHubのマージ済みPR証跡・静的検査・合成ガード試験を秘密値なしのpreflight jobで検証し、成功後のみdeploy jobのmain限定Environmentを参照する。通常CIの成功はAIが別途確認する。Wranglerはlock済み4.34.0をnpm ci（秘密値を渡さない）で準備し、Cloudflareの必要stepだけに認証情報を渡す。
- 配信対象は public/ のみ。配信対象SHAはマーカーのみを追加したmainのマージSHAであり、承認済みtargetShaの静的ファイルと同一。release.txtにこのマージSHAを出力し、HTTP 200・固定HTMLマーカー workshop-app-ready・SHA一致を検証。
- 失敗時は自動再配信しない。AIがActions・Cloudflareの証跡を確認し、同じActionのRe-runは禁止。再配信が必要なら新規の個別承認と操作IDで作成し直す。初回作成済みなら firstCreate=false。配信成功後の応答未確認だけの場合は、まずHTTP/公開SHA・Cloudflareの配信証跡を読取確認し、再配信なしで判定する。
- AIはGitHub Actionsの実行結果、URL、承認対象SHAと配信SHAを報告。本人は初回のHello Worldと最終画面を確認する。
- 公開フォルダに機密・実データを置かない。API/DB/認証/独自ドメイン/課金は今回の対象外。

マーカー専用のPR・SHA・操作IDは技術的に検証します。人とAIが同じGitHubアカウントで操作する場合、承認者と実行者の識別をこのWorkflowだけで強制することはできないため、AGENTS.mdの役割分担・承認記録を維持します。

参考: [GitHub Environments](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments) / [Direct Upload CI](https://developers.cloudflare.com/pages/how-to/use-direct-upload-with-continuous-integration/) / [Wrangler Pages](https://developers.cloudflare.com/workers/wrangler/commands/pages/) / [Pages Limits](https://developers.cloudflare.com/pages/platform/limits/)
