# ASCII の桁列と十進指数を返すまでの変換時間

2026年12月8日、PR #20561 を基点にしたベンチマーク用 Ruby（`24b6a8f61d`）を使い、Apple M4 で5方式を測定した。有限な binary64 の絶対値を ASCII の有効数字と十進指数の組に変換する。たとえば 0.0125 の結果は `("125", -4)` で、125 × 10⁻⁴ を表す。

## 混合170万値

1値あたりのプロセス CPU 時間。中央値と範囲は7巡のサンプルから算出した。時間比は同じ巡の Żmij に対する比の中央値。

| 方式 | 中央値 (ns/値) | 最小〜最大 (ns/値) | 時間比 |
|---|---:|---:|---:|
| Żmij | 52.45 | 49.94〜56.83 | 1.000 |
| PR #20557 (fpfmt) | 54.09 | 48.95〜57.29 | 1.009 |
| Schubfach | 56.84 | 55.63〜68.63 | 1.102 |
| fpconv (Grisu2) | 74.83 | 71.21〜81.94 | 1.408 |
| Gay dtoa | 1,183.14 | 1,124.12〜1,274.23 | 22.715 |

混合プールで PR #20557 の時間が Żmij より短かったのは7巡中2巡。

## 入力の桁数別

各組10万値。先頭列はデータ生成時に指定した有効桁数で、各セルは ns/値の7巡中央値。混合プールはこの17組を混ぜたもの。

| 有効桁数 | Żmij | PR #20557 (fpfmt) | Schubfach | fpconv (Grisu2) | Gay dtoa |
|---:|---:|---:|---:|---:|---:|
| 1 | 28.20 | 34.07 | 31.44 | 50.06 | 553.63 |
| 2 | 31.96 | 37.64 | 36.87 | 53.96 | 642.20 |
| 3 | 33.73 | 37.83 | 37.43 | 55.03 | 710.56 |
| 4 | 32.09 | 37.26 | 36.42 | 55.30 | 783.08 |
| 5 | 33.58 | 36.68 | 36.15 | 56.54 | 836.84 |
| 6 | 32.45 | 36.63 | 35.92 | 58.30 | 895.43 |
| 7 | 32.32 | 37.82 | 36.95 | 60.41 | 978.83 |
| 8 | 31.37 | 37.40 | 35.99 | 59.77 | 1,037.25 |
| 9 | 30.94 | 34.81 | 35.11 | 61.17 | 1,118.06 |
| 10 | 30.62 | 34.79 | 34.70 | 63.33 | 1,176.30 |
| 11 | 31.41 | 34.92 | 35.23 | 65.19 | 1,230.17 |
| 12 | 31.41 | 34.79 | 37.40 | 66.63 | 1,318.14 |
| 13 | 32.69 | 36.92 | 36.36 | 71.04 | 1,392.05 |
| 14 | 31.96 | 35.59 | 36.12 | 69.70 | 1,525.05 |
| 15 | 32.48 | 35.80 | 36.40 | 76.03 | 1,616.24 |
| 16 | 28.80 | 34.38 | 35.29 | 73.22 | 1,588.98 |
| 17 | 43.77 | 41.04 | 43.21 | 88.40 | 1,656.65 |

## 計測区間と出力の検証

Żmij・Schubfach・fpfmt はそれぞれのアルゴリズムで求めた整数の仮数と指数を受け、共通の関数で末尾ゼロを1桁ずつ除き、ASCII にする。この3方式の値には共通の ASCII 化のコストが入る。各ライブラリ固有の高速な桁書き出しルーチンはこの比較の対象外。Gay dtoa は返された桁列を共通の出力バッファにコピーして元の領域を解放する。fpconv は Grisu2 が生成した桁列を直接使い、末尾ゼロを除く。[計測した C ループ](../2026-12-07-common-parser/kernel.c)

入力の絶対値化は計測前に行った。C のループが値ごとに受け取るのは桁列・長さ・指数で、同じコンパイラバリアで出力を保持する。小数点・指数記号の付与、Ruby String の生成、読み戻しは計測区間の外。各条件で入力を2周してウォームアップし、GC 後、混合は1秒以上、桁数別は0.1秒以上のプロセス CPU 時間を測った。7巡の間で入力組と方式の順を回転・反転した。90条件、計630サンプル。[生データ](samples.jsonl)・[集計 CSV](summary.csv)・[ビルドと入力の識別情報](environment.json)

混合1,700,000値と境界値など108,118値では、Żmij・Schubfach・fpfmt・Gay dtoa の桁列と指数が CPython の最短表記と全件一致した。fpconv の表現が異なったのは混合3,148件、追加の入力132件。共通の `ruby_strtod` で読み戻すと、5方式ともすべて元の絶対値に一致した。[検証結果](verification.json)

## 再現

このディレクトリで `python3 summarize.py` を実行すると、生データから集計 CSV を再生成できる。再計測には、このブランチの Ruby ビルド（比較用拡張を含む）、[既存の固定入力](../2026-11-13-four-way/input_metadata.json)、macOS を使う。リポジトリのルートで `BUILD` を Ruby のビルドディレクトリの絶対パスに設定して実行する。検証用の入力の作成には [既存の入力生成処理](../2026-12-07-pr20557/prepare.py) を利用する。

```sh
root=$PWD
kernel=$root/benchmark/dtoa_results/2026-12-07-common-parser
data=$root/build-benchmark/dtoa-data
api=$root/build-api-benchmark-20261112/data
work=$(mktemp -d)
python3 "$kernel/prepare.py" "$root" "$data" "$work"
python3 "$kernel/build_kernel.py" "$root" "$BUILD" "$work/bundle"
python3 -c 'from pathlib import Path; import runpy,sys; runpy.run_path(sys.argv[1])["generate"](Path(sys.argv[2]), Path(sys.argv[3]))' "$kernel/../2026-12-07-pr20557/prepare.py" "$work/parse" "$api"
arch=$(basename "$(find "$BUILD/.ext" -maxdepth 1 -type d -name '*-darwin*')")
for action in verify measure-digits; do
  "$BUILD/ruby" --disable-gems -I"$root/lib" -I"$BUILD" -I"$BUILD/.ext/common" -I"$BUILD/.ext/$arch" \
    "$kernel/measure.rb" "$work/bundle" "$data" "$work" "$action" "$work/parse" "$api" || exit 1
done
python3 "$root/benchmark/dtoa_results/2026-12-08-ascii-digits/summarize.py" "$work"
```
