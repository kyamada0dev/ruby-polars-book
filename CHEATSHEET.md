# pandas / matplotlib → Ruby(Polars / ruviz) 対応表

Python の書籍（pandas + matplotlib, notebook）を Ruby に移すときの逆引き。
`python` 列は pandas、`ruby` 列は Polars for Ruby（`require "polars"`）。

## 基本の心構え

- **列への代入ではなく式**: pandas の `df["c"] = ...` は Polars では
  `df.with_columns((式).alias("c"))`。DataFrame は不変、式を足していく。
- **式 API**: `Polars.col("x")` が列参照、`Polars.lit(1)` が定数。`+ - * / > < & |` が使える。
- **遅延実行**: `scan_csv(...).…​.collect` で述語/射影プッシュダウン。pandas に相当なし。
- **欠損**: `np.nan` ではなく `null`。`fill_null` / `drop_nulls`。

## 構築・入出力

| python (pandas) | ruby (Polars) |
|---|---|
| `pd.DataFrame({"a":[1,2]})` | `Polars::DataFrame.new({"a"=>[1,2]})` |
| `pd.DataFrame(records)` | `Polars::DataFrame.new(records)` |
| `pd.read_csv("f.csv")` | `Polars.read_csv("f.csv")` |
| `pd.read_csv(..., parse_dates=["d"])` | `Polars.read_csv(..., try_parse_dates: true)` |
| （遅延） | `Polars.scan_csv("f.csv").….collect` |
| `pd.read_parquet("f.parquet")` | `Polars.read_parquet("f.parquet")` |
| `df.to_csv("o.csv", index=False)` | `df.write_csv("o.csv")` |
| `df.to_parquet("o.parquet")` | `df.write_parquet("o.parquet")` |

## 確認・選択

| python | ruby |
|---|---|
| `df.shape` / `df.columns` | `df.shape` / `df.columns` |
| `df.dtypes` | `df.schema` |
| `df.head(5)` / `df.tail(5)` | `df.head(5)` / `df.tail(5)` |
| `df.describe()` | `df.describe` |
| `df["a"]` | `df["a"]`（Series） |
| `df[["a","b"]]` | `df.select(["a","b"])` |
| `df.a` | `df["a"]`（ドットアクセスは無い） |

## 変換・列追加

| python | ruby |
|---|---|
| `df["c"] = df.a + df.b` | `df.with_columns((Polars.col("a")+Polars.col("b")).alias("c"))` |
| `df["a2"] = df.a**2` | `df.with_columns((Polars.col("a")**2).alias("a2"))` |
| `df["x"].astype(float)` | `Polars.col("x").cast(Polars::Float64)` |
| `df.rename(columns={"a":"A"})` | `df.rename("a" => "A")` |
| `df.assign(c=...)` | `df.with_columns(...alias("c"))` |

## 絞り込み・並べ替え

| python | ruby |
|---|---|
| `df[df.units > 80]` | `df.filter(Polars.col("units") > 80)` |
| `df[(df.r=="East") & (df.u>50)]` | `df.filter((Polars.col("r")=="East") & (Polars.col("u")>50))` |
| `df.sort_values("x", ascending=False)` | `df.sort("x", descending: true)` |
| `df.sort_values(["a","b"])` | `df.sort(["a","b"])` |
| `df.head(3)` 上位 | `df.sort("x", descending: true).head(3)` |

## 欠損

| python | ruby |
|---|---|
| `df.dropna()` | `df.drop_nulls` |
| `df.fillna(0)` | `df.fill_null(0)` / `Polars.col("x").fill_null(0)` |
| `df.isna().sum()` | `df["x"].null_count` / 各列 `null_count` |

## 集計・グループ

| python | ruby |
|---|---|
| `df.groupby("r")["u"].sum()` | `df.group_by("r").agg(Polars.col("u").sum.alias("u"))` |
| `df.groupby("r").agg({"u":"sum","p":"mean"})` | `df.group_by("r").agg(Polars.col("u").sum.alias("u"), Polars.col("p").mean.alias("p"))` |
| `df.groupby([a,b]).size()` | `df.group_by([a,b]).agg(Polars.len.alias("n"))` |
| `df["u"].sum()/mean()/min()/max()` | `df["u"].sum / .mean / .min / .max` |
| `df["d"].dt.month` | `Polars.col("d").dt.month` |
| `pd.pivot_table(df, values, index, columns, aggfunc)` | `df.pivot(values:, index:, columns:, aggregate_function:)` |
| `df.melt(...)` | `df.melt(...)` / `df.unpivot(...)` |

## 結合

| python | ruby |
|---|---|
| `a.merge(b, on="k", how="left")` | `a.join(b, on: "k", how: "left")` |
| `pd.concat([a,b])`（縦） | `Polars.concat([a,b])` |
| `pd.concat([a,b], axis=1)`（横） | `a.hstack(b)` |

## numpy ↔ numo（数値計算へ）

| python | ruby |
|---|---|
| `df["x"].to_numpy()` | `df["x"].to_numo` |
| `df[cols].to_numpy()` | `df.select(cols).to_numo` |
| `pd.DataFrame(ndarray, columns=…)` | `Polars::DataFrame.from_numo(arr, schema: […])` |
| `np.linalg.lstsq` / `statsmodels OLS` | `df.lstsq("target")`（faer, Rust 内完結） |
| `np.linalg.svd/eig/inv` | `Numo::Linalg.*` または `Faer.*`（../ruby-faer 参照） |

## 作図（matplotlib → ruviz）

ruviz は `Ruviz.plot.…​.save(path)`。`plt.show()` は無く**ファイル保存**（拡張子で PNG/SVG/PDF）。

| python (matplotlib) | ruby (ruviz) |
|---|---|
| `plt.plot(x, y)` | `Ruviz.plot.line(x, y)` |
| `plt.scatter(x, y)` | `Ruviz.plot.scatter(x, y)` |
| `plt.bar(cat, val)` | `Ruviz.plot.bar(cat_array, val)` |
| `plt.hist(x, bins=8)` | `Ruviz.plot.histogram(x, bins: 8)` |
| `plt.title/xlabel/ylabel` | `.title(…)/.xlabel(…)/.ylabel(…)` |
| `plt.yscale("log")` | `.yscale(:log)` |
| `plt.legend()` | `.legend(:upper_right)` |
| `plt.grid(True)` | `.grid(true)` |
| `plt.savefig("f.png")` | `.save("f.png")` |
| `plt.subplots(r, c)` | `Ruviz.subplots(r, c)`（`subplot`/`save`） |

> x, y には Polars の Series や Numo 配列をそのまま渡せる（ネイティブ経路、Ruby Array を介さない）。
> ruviz 側で未実装のプロット種別は [`../TODO.md`](../TODO.md) を参照。
