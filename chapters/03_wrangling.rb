# 第3章 — データ整形（filter / groupby / join / 欠損）pandas → Polars
#
# 実行: bundle exec ruby chapters/03_wrangling.rb
require "polars"

sales   = Polars.read_csv(File.expand_path("../data/sales.csv",   __dir__), try_parse_dates: true)
regions = Polars.read_csv(File.expand_path("../data/regions.csv", __dir__))

puts "== 1. 行の絞り込み（boolean mask） =="
# pandas: sales[sales["units"] > 80]
puts sales.filter(Polars.col("units") > 80).head
puts "複合条件:"
# pandas: sales[(sales.region=='East') & (sales.units>50)]
puts sales.filter((Polars.col("region") == "East") & (Polars.col("units") > 50)).head
puts

puts "== 2. 欠損の扱い =="
# units に空セルあり -> null。pandas: df.dropna() / df.fillna(0)
puts "null 件数: #{sales['units'].null_count}"
puts sales.with_columns(Polars.col("units").fill_null(0).alias("units")).head
puts

puts "== 3. 新しい列（売上）=="
# pandas: sales["revenue"] = sales.units * sales.price
sales = sales.with_columns(
  (Polars.col("units").fill_null(0) * Polars.col("price")).alias("revenue")
)
puts sales.head
puts

puts "== 4. グループ集計（groupby + agg） =="
# pandas: sales.groupby("region")["revenue"].agg(["sum","mean","count"])
by_region = sales.group_by("region").agg(
  Polars.col("revenue").sum.alias("revenue_sum"),
  Polars.col("revenue").mean.alias("revenue_mean"),
  Polars.col("units").sum.alias("units_sum")
).sort("revenue_sum", descending: true)
puts by_region
puts

puts "== 5. 複数キー + 月単位 =="
# pandas: sales.groupby([sales.date.dt.month, "product"])["units"].sum()
by_month = sales.with_columns(Polars.col("date").dt.month.alias("month"))
                .group_by(["month", "product"])
                .agg(Polars.col("units").sum.alias("units"))
                .sort(["month", "product"])
puts by_month
puts

puts "== 6. 結合（merge/join） =="
# pandas: sales.merge(regions, on="region", how="left")
joined = by_region.join(regions, on: "region", how: "left")
puts joined
puts "North は売上が無いので left join では現れない / regions 側の target が付く点に注意。"
puts

puts "== 7. ソート・上位 =="
# pandas: sales.sort_values("revenue", ascending=False).head(3)
puts sales.sort("revenue", descending: true).head(3)

puts
puts "ポイント: groupby は .agg(式...) で複数集計を一度に。式に alias を付けて列名を決める。"
