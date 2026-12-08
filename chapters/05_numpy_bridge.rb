# 第5章 — numpy/numo ブリッジと線形代数（numpy/statsmodels → numo/faer）
#
# pandas <-> numpy のように、Polars <-> Numo を行き来できる。回帰は faer で Rust 内完結。
#
# 実行: bundle exec ruby chapters/05_numpy_bridge.rb
require "polars"
require "numo/narray"

sales = Polars.read_csv(File.expand_path("../data/sales.csv", __dir__), try_parse_dates: true)
           .with_columns((Polars.col("units").fill_null(0) * Polars.col("price")).alias("revenue"))

puts "== 1. Series -> Numo（df.values / .to_numpy 相当） =="
# pandas: sales["revenue"].to_numpy()
rev = sales["revenue"].to_numo            # Numo::DFloat（ネイティブ bulk コピー）
p rev.class
puts "mean=#{rev.mean.round(2)}  std=#{rev.stddev.round(2)}  max=#{rev.max}"
puts

puts "== 2. DataFrame <-> Numo 行列 =="
# pandas: df[["units","price"]].to_numpy()
mat = sales.select(["units", "price"]).with_columns(Polars.col("units").fill_null(0)).to_numo
p mat.class
p mat.shape
# Numo から DataFrame に戻す（pd.DataFrame(ndarray, columns=...) 相当）
back = Polars::DataFrame.from_numo(mat, schema: ["units", "price"])
puts back.head(3)
puts

puts "== 3. 最小二乗回帰（revenue ~ units）を faer で（statsmodels/np.linalg.lstsq 相当） =="
# Rust 内で Polars -> faer -> Polars。Ruby 側に行列を materialize しない。
fit = sales.select(
  [
    Polars.lit(1.0).alias("intercept"),
    Polars.col("units").fill_null(0).cast(Polars::Float64).alias("units"),
    Polars.col("revenue").alias("revenue")
  ]
).lstsq("revenue")
puts fit
puts "=> intercept と units の係数（revenue ≈ intercept + coef*units）"

puts
puts "ポイント: to_numo/from_numo は Ruby Array を介さないネイティブ変換。重い計算は numo/faer に渡す。"
