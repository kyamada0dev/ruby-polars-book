# 第2章 — 入出力（pandas.read_csv → Polars.read_csv / scan_csv）
#
# 実行: bundle exec ruby chapters/02_io.rb
require "polars"

DATA = File.expand_path("../data/sales.csv", __dir__)

puts "== 1. CSV を読む（eager） =="
# pandas: pd.read_csv("data/sales.csv", parse_dates=["date"])
df = Polars.read_csv(DATA, try_parse_dates: true)
puts df.head
p df.schema
puts

puts "== 2. 遅延読み込み（scan_csv）+ クエリ最適化 =="
# pandas には無い。必要な列・行だけ読む遅延パイプライン。
# python(polars): pl.scan_csv(...).filter(...).select(...).collect()
lazy = Polars.scan_csv(DATA, try_parse_dates: true)
            .filter(Polars.col("region") == "East")
            .select(["date", "product", "units"])
puts lazy.collect.head
puts

puts "== 3. Hash / 配列から作る =="
# pandas: pd.DataFrame(records)
records = [{ "x" => 1, "y" => "a" }, { "x" => 2, "y" => "b" }]
puts Polars::DataFrame.new(records)
puts

puts "== 4. 書き出す =="
# pandas: df.to_csv("out.csv", index=False) / df.to_parquet(...)
require "tmpdir"
Dir.mktmpdir do |dir|
  out = File.join(dir, "out.csv")
  df.write_csv(out)
  puts "wrote #{out} (#{File.size(out)} bytes)"
  # Parquet も同様: df.write_parquet(path) / Polars.read_parquet(path)
end

puts
puts "ポイント: 大きいデータは read_csv より scan_csv +（filter/select）→ collect が速い（述語・射影プッシュダウン）。"
