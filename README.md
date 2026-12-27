# ai-driven-webapp-workshop-template

AI駆動開発の実践合宿・勉強会向け軽量Webアプリテンプレート。

## ゴール
AIにコードを書かせるだけでなく、業務の困り事を言語化し、設計・計画・実装・テスト・受入をつなげて、後から安全に変更できることを体験する。

## 始め方
1. GitHubで自分のリポジトリを準備する。このリポジトリがテンプレートとして設定されていれば「Use this template」を使う。表示されなければファイルを自分の新規リポジトリへコピーする。元のリポジトリや他の利用者のプロジェクトを編集しない。
2. 自分のGoogle Driveに作業フォルダを作り、Claudeと自分のGitHub・Driveを接続する。Claudeに対象リポジトリと扱うDrive文書を指定し、読み取りできるか確かめる。
3. [AGENTS.md](AGENTS.md) と [CLAUDE.md](CLAUDE.md) を最初に確認する。
4. Claudeと壁打ちして、業務課題・利用者・完成条件・対象外を決める。[要件・設計書の雛形](docs/requirements-design-template.md) をDriveのドキュメントにコピーして記録する。
5. [WBSの雛形](docs/wbs-template.md) をGoogleスプレッドシートにコピーし、作業・依存・成果物・完了条件を具体化する。
6. WBSから [Issueの雛形](.github/ISSUE_TEMPLATE/work-item.md) を使ってIssueを作成する。WBS IDをIssueに、Issue URLをWBSに記録する。
7. Issueごとのブランチで最小限の実装を行い、[テストの雛形](docs/test-template.md) に期待値・実績・証跡を記録する。要件変更時は [変更記録の雛形](docs/change-template.md) を使う。
8. [PRの雛形](.github/pull_request_template.md) を使い、差分・テスト結果・未確認事項を確認する。人が受入判断をしてからマージする。

## 正本と情報管理
- Google Drive：要件、設計、WBS、変更判断・受入記録。
- GitHub：Issue、PR、ソース、開発ルール、公開可能なテスト証跡。
- リポジトリ内の `docs/` はコピー用雛形。確定した業務仕様はDriveで一元管理し、GitHubへ重複保存しない。公開repoでは私的リンクや機密内容を公開しない。版・節番号・WBS IDを記し、必要なDrive文書は権限のある会話で参照する。
- 状態の更新は証跡に基づく。未確認を完了にしない。

## 演習
[期限管理の架空事例](examples/deadline-tracker.md) を使うか、自分の題材を選ぶ。最初は静的HTML/CSS/JavaScriptで十分か検討する。完成したアプリは含まれていない。ローカルで実際に操作し、正常・境界・異常系を確認する。Cloudflare等での公開は必要なときに公開範囲と条件を判断する。

## ライセンス
[MIT License](LICENSE)
