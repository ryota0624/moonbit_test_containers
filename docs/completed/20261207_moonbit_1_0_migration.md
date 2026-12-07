# 完了報告: MoonBit 1.0 (moonc v1.0.0-rc1) 対応

## 実装内容
- `moon.mod.json` を `moon.mod` に移行（`moon fmt` の自動移行）。`exclude` は `.moonignore` に移動
- standalone `moonbitlang/async` 依存を削除し、`moonbitlang/core/async` / `async/process` / `async/http` / `async/js_async` を target 別 import に変更
- `supported_targets = "native+js"` に変更し、`cmd/main` にも明示
- `@process.collect_output_merged` を `@process.run(stdout=Collect, stderr=DuplicateStdout)` で再実装（native）
- `@strconv.parse_int` → `@string.parse_int`
- `@async.sleep` が `noraise` になったため不要な `catch` を削除
- `not(...)` → `!`、`derive(Show)` → `derive(Debug, Eq)` + 手書き `Show`
- JS FFI の `Array` を `FixedArray` に変更
- README のインストール手順と AGENTS.md を新形式に更新

## 技術的な決定事項
- `mizchi/x/process` ではなく core の `@process.run` を採用
  - 理由: 追加依存なしで merged output を取得でき、`#cfg(target="native")` import により js target に影響しない
- `WaitStrategy` の `Show` は従来の derive 形式（例: `HttpGet("/", 200)`）を維持
- `TestContainerError` の `Show` は既存 `to_string()` の人間向けメッセージを出力（core の error type 方針に合わせた。従来の derive 形式から出力が変わる）
- cancellation は `catch` で捕捉されないため、`defer`/`errdefer`/`handle_cancellation` の追加は不要と判断

## 変更ファイル一覧
- 追加: `moon.mod`, `.moonignore`, `show_wbtest.mbt`, 本ドキュメント, steering ドキュメント
- 削除: `moon.mod.json`
- 変更: `moon.pkg`, `cmd/main/moon.pkg`, `*.mbt`（API 移行・fmt）, `pkg.generated.mbti`, `README.mbt.md`, `AGENTS.md`

## テスト
- `moon check --target native` / `--target js`
- `moon test --target native`: 26 passed
- `moon test --target js` (Node.js 20): 26 passed
- `moon package --list`: docs / .github / .githooks が除外されることを確認
- 存在しないコマンドに対する `@process.run` のエラーが `No such file or directory` を含み、Docker 未インストール判定が維持されることを確認

## 今後の課題・改善点
- [ ] js の `exec_docker` は同期 FFI のため `unused_async` warning が残る（API 互換のため `async` を維持）
- [ ] GitHub 上の version は 0.0.4、mooncakes は 0.0.5。version bump はリリース時に別途実施

## 参考資料
- `moonbitlang/core/async/process` README（Collect Merged Output）
- `moonbitlang/core/async` README（Task cancellation）
