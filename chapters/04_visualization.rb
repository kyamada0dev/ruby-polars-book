# 第4章 — 可視化（matplotlib → ruviz）
#
# Polars の Series をそのまま ruviz に渡せる（ネイティブ経路、Ruby Array を介さない）。
# 画像は output/ に保存（matplotlib の plt.savefig 相当。plt.show は無いのでファイルで確認）。
#
# 実行: bundle exec ruby chapters/04_visualization.rb
require "polars"
require "ruviz"
require "fileutils"

OUT = File.expand_path("../output", __dir__)
FileUtils.mkdir_p(OUT)

sales = Polars.read_csv(File.expand_path("../data/sales.csv", __dir__), try_parse_dates: true)
           .with_columns((Polars.col("units").fill_null(0) * Polars.col("price")).alias("revenue"))

# 月ごとの売上合計（折れ線用）
monthly = sales.with_columns(Polars.col("date").dt.month.alias("month"))
               .group_by("month").agg(Polars.col("revenue").sum.alias("revenue"))
               .sort("month")

puts "== 1. 折れ線（plt.plot） =="
# matplotlib: plt.plot(monthly.month, monthly.revenue)
Ruviz.plot
     .size_px(720, 420)
     .title("Monthly revenue")
     .xlabel("month").ylabel("revenue")
     .line(monthly["month"], monthly["revenue"], label: "revenue", color: "#2563eb", width: 2.0)
     .grid(true)
     .save(File.join(OUT, "01_line.png"))

puts "== 2. 棒グラフ（plt.bar / df.plot.bar） =="
# matplotlib: plt.bar(region, revenue)
by_region = sales.group_by("region").agg(Polars.col("revenue").sum.alias("revenue")).sort("region")
Ruviz.plot
     .size_px(600, 400)
     .title("Revenue by region")
     .xlabel("region").ylabel("revenue")
     .bar(by_region["region"].to_a, by_region["revenue"])
     .save(File.join(OUT, "02_bar.png"))

puts "== 3. 散布図（plt.scatter） =="
# matplotlib: plt.scatter(units, revenue)
Ruviz.plot
     .size_px(600, 400)
     .title("units vs revenue")
     .xlabel("units").ylabel("revenue")
     .scatter(sales["units"].fill_null(0), sales["revenue"], color: "#db2777")
     .grid(true)
     .save(File.join(OUT, "03_scatter.png"))

puts "== 4. ヒストグラム（plt.hist） =="
# matplotlib: plt.hist(units, bins=8)
Ruviz.plot
     .size_px(600, 400)
     .title("distribution of units")
     .xlabel("units").ylabel("count")
     .histogram(sales["units"].fill_null(0), bins: 8, color: "#16a34a")
     .save(File.join(OUT, "04_hist.png"))

puts "保存先: #{OUT}"
Dir[File.join(OUT, "*.png")].sort.each { |f| puts "  #{File.basename(f)} (#{File.size(f)} bytes)" }

puts
puts "ポイント: plt.show() の代わりに save(path)。拡張子で PNG/SVG/PDF を切替。Series はネイティブで渡る。"
