# Steering: `--expose` の復元

## 目的・背景
v0.0.6 の `ContainerImage::start` が `docker run -P` だけを渡しており、EXPOSE 宣言のない image（例: `google/cloud-sdk:emulators`）ではポートが公開されず `Failed to get port mappings` になる。v0.0.5 の publish 元だった `impl-run-test-on-github-actions` ブランチの fa808d2（`--expose` 追加）が main にマージされていなかった。

## ゴール
- `with_exposed_port` で指定したポートが、image の EXPOSE 宣言の有無に関係なく公開される

## アプローチ
- fa808d2 を cherry-pick する
- `docker run` 引数の組み立てを `ContainerImage::build_run_args` に切り出し、Docker なしでテストできるようにする

## スコープ
- 含む: `--expose` の復元と回帰テスト
- 含まない: version bump、publish

## 影響範囲
- `container.mbt`、`expose_ports_wbtest.mbt`
