# 第1章 — DataFrame の基礎（pandas → Polars）
#
#   python:  import pandas as pd
#   ruby:    require "polars"
#
# 実行: bundle exec ruby chapters/01_dataframe_basics.rb
require "polars"

puts "== 1. DataFrame を作る =="
# pandas: pd.DataFrame({"a":[1,2,3], "b":[4,5,6]})
df = Polars::DataFrame.new({ "a" => [1, 2, 3], "b" => [4.0, 5.0, 6.0] })
puts df
puts

puts "== 2. 形・列・型を見る =="
# pandas: df.shape / df.columns / df.dtypes / df.head()
p df.shape                 # [3, 2]
p df.columns               # ["a", "b"]
p df.schema                # {"a"=>Int64, "b"=>Float64}
puts df.head(2)
puts

puts "== 3. 列を選ぶ =="
# pandas: df["a"]            -> Series
s = df["a"]
p s.to_a
# pandas: df[["a","b"]]      -> DataFrame
puts df.select(["a", "b"])
# pandas: df.select_dtypes(...) 的に式でも選べる
puts df.select(Polars.col("a"))
puts

puts "== 4. 列を足す / 変換する（代入ではなく with_columns） =="
# pandas: df["c"] = df["a"] + df["b"]
df2 = df.with_columns((Polars.col("a") + Polars.col("b")).alias("c"))
puts df2
# pandas: df["a2"] = df["a"] ** 2
df2 = df2.with_columns((Polars.col("a") ** 2).alias("a2"))
puts df2
puts

puts "== 5. 要約統計 =="
# pandas: df.describe()
puts df2.describe

puts
puts "ポイント: pandas は列へ代入(df['c']=...)だが、Polars は式を with_columns で足す（不変・遅延最適化しやすい）。"
