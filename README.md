# ruby-polars-book

Python + pandas + matplotlib（notebook）ベースの書籍を、**Ruby + Polars + ruviz** で
実装し直しながら学ぶための環境。[`ruby-dataviz-starter`](../ruby-dataviz-starter) と同じ
fork スタックを使い、章ごとのプレーン `.rb` スクリプトで進める（Jupyter は使わない）。

- **逆引き対応表** → [`CHEATSHEET.md`](CHEATSHEET.md)（pandas↔Polars、matplotlib↔ruviz）
- スタックの全体像 → [`../docs/overview.md`](../docs/overview.md)、設計原則 → [`../README.md`](../README.md)

## 使うもの（Python → Ruby 対応）

| 原書 (Python) | ここ (Ruby) |
|---|---|
| pandas | `polars-df`（Polars for Ruby, fork） |
| numpy | `numo-narray-alt` |
| matplotlib | `ruviz`（ruby-ruviz, fork） |
| numpy.linalg / statsmodels | `faer`（ruby-faer）/ `numo-linalg-alt` |
| Jupyter notebook | 章ごとの `.rb` を `bundle exec ruby` で実行 |

## セットアップ

前提は devbox（Ruby 4 / Rust / clang / OpenBLAS のツールチェーンを一括提供）。

```sh
cd ruby-polars-book
devbox shell          # nix ruby・rust・libclang・openblas を含む環境に入る
bundle install        # 初回は fork の native 拡張をビルド（polars のビルドで数分）
```

- 本環境の `devbox.json` には、devbox 既定の clang リンカ問題を避ける
  `CARGO_TARGET_X86_64_UNKNOWN_LINUX_GNU_LINKER=gcc` を入れてあるので、そのままビルドできる
  （背景は [`../docs/workflow.md`](../docs/workflow.md) / [`../README.md`](../README.md) の「既知の落とし穴」）。
- faer だけで足りる場合は `numo-linalg-alt` と openblas/flang を外して軽量化できる。

## 実行

```sh
bundle exec rake            # 全章を順に実行
bundle exec rake ch:03      # 3章だけ
bundle exec rake list       # 章の一覧

# 直接でも可
bundle exec ruby chapters/01_dataframe_basics.rb

# 対話的に試す（pandas を IPython で触る感覚）
bundle exec irb -r polars
```

作図（4章）は `output/` に PNG を保存する（`plt.show()` の代わり）。

## 章立て（汎用。書籍に合わせて増やす）

| ファイル | 内容（pandas 対応） |
|---|---|
| `chapters/01_dataframe_basics.rb` | DataFrame/Series 構築・確認・選択・列追加・describe |
| `chapters/02_io.rb` | `read_csv` / `scan_csv`(遅延) / 書き出し |
| `chapters/03_wrangling.rb` | filter / 欠損 / groupby+agg / 月集計 / join / sort |
| `chapters/04_visualization.rb` | matplotlib → ruviz（line/bar/scatter/hist） |
| `chapters/05_numpy_bridge.rb` | Polars↔Numo 変換 / faer で最小二乗回帰 |

`data/` にサンプル CSV（`sales.csv` / `regions.csv`）。書籍のデータに差し替えて使う。

## 書籍を移すときの進め方

1. 原書のセル（pandas/matplotlib）を 1 つ取り、[`CHEATSHEET.md`](CHEATSHEET.md) で Polars/ruviz に対応付ける。
2. 新しい章ファイル `chapters/NN_xxx.rb` に Ruby で書き、`bundle exec ruby` で結果を確認。
3. 迷ったら [Polars Python API](https://docs.pola.rs/api/python/stable/reference/index.html) を見る
   （Ruby 版はこれに追従。多くはほぼ同名メソッド）。
4. 重い数値計算は `to_numo` で Numo/faer に渡す（Ruby Array を介さないネイティブ経路）。

## 注意

- `Gemfile.lock` は gitignore（fork の先端を常に解決）。再現を固定したいならコミットする。
- fork を最新にするには `bundle update polars-df ruviz faer numo-linalg-alt`。
