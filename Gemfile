source "https://rubygems.org"

# Pandas→Polars / matplotlib→ruviz を Ruby で学ぶための環境。
# 数値/データフレーム/作図スタックは ruby-dataviz-starter と同じ fork 群
# （各 fork の既定ブランチ=main/master を追従）。詳細は ../README.md / ../docs/overview.md。

# --- DataFrame（pandas 相当） -------------------------------------------------
# Polars for Ruby（fork）: Numo ブリッジ(to_numo/from_numo) + faer 線形代数。
gem "polars-df",
    git: "https://github.com/kyamada0dev/ruby-polars.git"

# --- 数値配列（numpy 相当） --------------------------------------------------
gem "numo-narray-alt"

# LAPACK バックエンドの線形代数（広カバレッジ）。faer だけで足りるなら外してよい。
gem "numo-linalg-alt",
    git: "https://github.com/kyamada0dev/numo-linalg-alt.git"

# 純 Rust 線形代数（BLAS 不要・軽量）。
gem "faer",
    git: "https://github.com/kyamada0dev/ruby-faer.git"

# --- 作図（matplotlib 相当） -------------------------------------------------
gem "ruviz",
    git: "https://github.com/kyamada0dev/ruby-ruviz.git"

# --- 学習用ユーティリティ（Ruby 4.0 で default gems から外れたもの含む） ------
gem "csv"        # CSV 読み書き
gem "irb"        # 対話的に試す（bundle exec irb -r polars）
gem "rake"       # 章の実行タスク
gem "minitest"   # 自分の実装を検算したいとき
