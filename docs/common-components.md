# 共通UI部品（任意）

静的HTMLの入力欄、ボタン、カード、状態通知、表の見た目を最小限共通化したCSSです。業務の要件、画面構成、入力検証、保存、テスト、期限判定は演習で設計します。JavaScript、依存ライブラリ、外部通信、認証、DBは付属しません。

- `public/assets/workshop-ui.css` を使う場合はHTMLから相対パスで読み込む（public/index.htmlからはassets/workshop-ui.css）。
- 単一HTMLで演習する場合はCSS全文を `<style>` 内へコピーする。HTMLファイルだけでローカル表示できる。
- 下記は部品の使い方だけの例であり、完成アプリではない。

```html
<main class="ws-container">
  <section class="ws-card">
    <h1>画面名</h1>
    <form class="ws-form">
      <label class="ws-field">名称
        <input name="name" required>
      </label>
      <div class="ws-actions">
        <button type="button" class="ws-button">操作</button>
        <button type="button" class="ws-button ws-button--secondary">戻る</button>
      </div>
    </form>
    <p class="ws-notice" role="status">状態をここで伝える</p>
    <div class="ws-table-scroll" tabindex="0" role="region" aria-label="一覧">
      <table class="ws-table">
        <caption>一覧</caption>
        <thead><tr><th scope="col">項目</th><th scope="col">値</th></tr></thead>
        <tbody><!-- 演習で作成 --></tbody>
      </table>
    </div>
  </section>
</main>
```

実際のアプリではボタンに処理をつなぎ、エラー・空状態・読込中・成功・未確認を文字で区別する。入力項目にラベル、必須項目に必要な説明、表に見出しを付ける。スマホとキーボードで操作し、フォーカス、タップ領域、文字折返し、無効状態を確認する。CSSの採用だけでは操作や受入の合格を意味しない。

## 流用元とライセンス

- [簡易WebテンプレートのUI指針](https://github.com/ha-rookie/ai-driven-webapp-template/blob/2ab3ac8bbfe5b689da659a44384295e628244ef1/docs/instructions/frontend-ui.md)：スマホ表示、focus、disabled、色以外の状態表示。
- [業務Webテンプレートの共通CSS](https://github.com/ha-rookie/ai-driven-fullstack-webapp-template/blob/a5f82f4b5b1410ba40806ceb3f3c6f9a010a0473/src/workhub-business.css) と [基本CSS](https://github.com/ha-rookie/ai-driven-fullstack-webapp-template/blob/a5f82f4b5b1410ba40806ceb3f3c6f9a010a0473/src/workhub.css)：フォーム、カード、ボタンのパターンと配色を小規模・依存なしのCSSとして再構成。固有ロゴや画面、業務データ、JS実装は含めない。

両原本は MIT License、Copyright (c) 2026 ha-rookie。本リポジトリの LICENSE を維持する。
