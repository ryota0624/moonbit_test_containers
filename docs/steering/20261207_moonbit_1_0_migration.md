# Steering: MoonBit 1.0 (moonc v1.0.0-rc1) 対応

## 目的・背景
最新の moon / moonc v1.0.0-rc1 で `moon.mod.json`、`exclude`、standalone `moonbitlang/async`、`@strconv.parse_int` などが非対応・削除となり、check/test/publish ができなくなった。

## ゴール
- `moon check` / `moon test` が native・js の両 target で通る
- `moon package` で publish 用パッケージが作成できる（実際の publish はしない）

## アプローチ
- `moon fmt` の自動移行で `moon.mod.json` → `moon.mod`、`moon.pkg` を新形式に変換（`exclude` は先に `.moonignore` に移す）
- `moonbitlang/async` 依存を削除し `moonbitlang/core/async*` を target 別 import に変更
- `@process.collect_output_merged` は core の `@process.run(stdout=Collect, stderr=DuplicateStdout)` で置き換える（追加依存なし）
- deprecated / unused warning を機械的に解消

## スコープ
- 含む: ビルド設定、API 移行、warning 解消、README のインストール手順更新
- 含まない: mooncakes への publish、version bump、機能追加

## 影響範囲
- `moon.mod`、`moon.pkg`、`cmd/main/moon.pkg`、`.moonignore`
- `docker_native.mbt`、`wait_strategy_native.mbt`、`docker_js.mbt`、`wait_strategy_js.mbt`、`docker_executor.mbt`、`container.mbt`、`wait_strategy.mbt`、`types.mbt`、`error.mbt`
