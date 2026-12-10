# Marshal の桁バッファをスタックに置いた後の再計測

Żmij の `Marshal.dump` を変更したコミットは `f8a8e427eb`、修正前は親の `0970ec003b`。binary64 の有限非ゼロ値では、`w_float` が17バイトのスタックバッファを `ruby_zmij_shortest_digits` に渡し、返された有効桁と小数点位置で Marshal の出力を組み立てる。整数専用経路は両版で有効。ベンチマークは実際の `Marshal.dump(f)` を呼ぶ。[Ruby 本体の実装](../../../marshal.c)・[計測式と入力](../../dtoa_pr/workloads.rb)

## 共通基点での比較

各方式を6回実行した中央値。単位は百万件/秒。`rand` は `0.0 <= f < 1.0`、整数値は `rand(1_000_000).to_f`。共通基点は PR #20561 を含む `3e68b1efb8` で、全方式が PR #20557 のパーサーを使う。

| 入力と操作 | Gay | #19309 | #18373 | #20557 | json.gem fpconv | Żmij |
|---|---:|---:|---:|---:|---:|---:|
| `Marshal.dump` 単位区間 | 1.15 | 5.25 | 4.54 | 4.92 | NA | 5.11 |
| `Marshal.dump` 整数値 | 4.40 | 6.31 | 5.14 | 5.86 | NA | 6.25 |
| `Float#to_s` 混合170万件 | 1.19 | 11.02 | 9.95 | 11.11 | 9.47 | 13.21 |

`Marshal.dump` で Żmij が #20557 を上回ったのは、どちらの入力でも6回中5回。#19309 を上回ったのは単位区間で3回、整数値で2回だった。各 PR の元の Ruby を使う別表では、#20557 が単位区間で 4.97、整数値で 6.38、Żmij がそれぞれ 4.83、5.38 百万件/秒だった。この別表には Ruby 本体やパーサーの違いも含まれる。[全項目・出力桁数別・元の各 PR の表](tables.md)・[中央値と最小・最大値](summary.csv)・[全1,680標本](samples.csv)

## Żmij の修正前後を直接比較

同じビルド設定の修正前後の Ruby を交互に起動し、組ごとに先に実行する版を入れ替えた。毎回同じワークロード一式を実行し、`Marshal.dump` の2項目を集計した。各版の列は6回の中央値で、増減率は各組の「修正後 ÷ 修正前 − 1」の中央値。[比較スクリプト](compare_marshal.py)・[6組の生データ](marshal_before_after.csv)

| `Marshal.dump` の入力 | 修正前（百万件/秒） | 修正後（百万件/秒） | 組ごとの増減率の中央値 | 修正後が速かった組 |
|---|---:|---:|---:|---:|
| 単位区間の乱数 | 4.25 | 4.63 | +13.9% | 5/6 |
| 整数値の Float | 5.21 | 5.34 | +1.1% | 3/6 |

整数値では組ごとの増減率が −11.4% から +16.9% に広がった。この入力で安定した高速化は確認できなかった。

## 出力の照合

混合170万件と境界値12,336件を両方の Ruby で1件ずつ dump し、レコードの長さと全バイトを `cmp` で比較した。1,712,336件すべて一致した。境界値には正負のゼロ、非正規化数、最大有限値、無限大、NaN、各2のべき乗の前後、整数経路の上限を含む。照合した出力の SHA-256 は両版とも `ca5ffc95f9088ce0fc7075a7c7d4b1c3019a4fc8819466ef1f77dd08d224ff2e`。[照合スクリプト](marshal_bytes.rb)

Float・Marshal・sprintf 関連テストは PR ブランチで852件、71,702アサーション、比較用の拡張を含むベンチマークブランチで859件、71,909アサーション。両方とも失敗・エラーは0件で、32ビット専用の `TestSprintf#test_integer_float_precision_too_big` が1件スキップされた。Marshal の仕様テストは502例、724検査で全件成功した。

## 計測条件と再現

2026年12月8日、Apple M4、macOS 26.7.3、Apple Clang 21.0.0、C99、`-O3 -fno-fast-math`。YJIT・ZJIT を無効にして実行した。各プロセスの乱数シードは42。Marshal は1,000件を32周する区間を8回計測した。入力準備とウォームアップを済ませ、各区間では GC を停止してから時計を開始し、計時後に元に戻した。[計時コード](../../dtoa_pr/timing.rb)・[ビルド・再現手順](../../dtoa_pr/README.md#reproduction)

共通基点の Żmij と fpconv、元の各 PR を比較する表の Żmij を再ビルドした。他の8実行ファイルは前回保存したものをそのまま使い、全方式を測り直した。元の各 PR の表では従来の macOS ビルドに合わせ、Żmij の configure に `--with-openssl-dir=/opt/homebrew/opt/openssl@3`、`--with-libyaml-dir=/opt/homebrew/opt/libyaml`、`--with-gmp-dir=/opt/homebrew/opt/gmp` を指定した。混合入力の SHA-256 と各有効桁数の件数は前回と一致した。fpconv の Marshal および精度指定の `sprintf` は NA。[ビルドと入力の SHA-256](environment.json)・[修正前の計測記録](../2026-12-08-public-api/README.ja.md)

修正前後の直接比較とバイト照合を再現するには、共通基点のビルド手順で両コミットの Ruby を用意し、このディレクトリで次を実行する。`OLD_RUBY`、`NEW_RUBY` は実行ファイル、`MIXED` は混合入力のパス。

```sh
python3 compare_marshal.py "$OLD_RUBY" "$NEW_RUBY" ../../dtoa_pr/workloads.rb rerun.csv
"$OLD_RUBY" --disable-gems marshal_bytes.rb "$MIXED" > old.dump
"$NEW_RUBY" --disable-gems marshal_bytes.rb "$MIXED" > new.dump
cmp old.dump new.dump
```
