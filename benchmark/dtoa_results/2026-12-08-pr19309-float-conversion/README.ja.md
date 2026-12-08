# PR #19309 の Float 変換ベンチマーク

2026年12月8日、[PR #20557 の比較コメント](https://github.com/ruby/ruby/pull/20557#issuecomment-7487386346)と同じ14項目を Apple M4 で実行した。表の単位は **k i/s（1,000周/秒）**。1周で1,000個の値を処理するため、表の 10.000 は毎秒1,000万個に相当する。各セルは独立プロセス6回の最高値。太字はその行の最高値を示す。全試行と中央値も保存した。[全840試行](samples.csv)・[集計](summary.csv)

## 各ブランチの Ruby を使った計測

コメントに挙がった4版と Żmij の PR 用ブランチを、それぞれのソースからビルドした。元の YAML をそのまま使い、各 Ruby の `Float#to_s`、`String#to_f`、`Kernel.Float`、`Marshal.dump/load` を呼んだ。各列には、それぞれの Ruby 本体・パーサー・文字列整形の違いも含まれる。[使用した YAML](float_conversion.yml)

| 項目 | master | #19309 | #18373 | #20557 | Żmij |
|---|---:|---:|---:|---:|---:|
| `to_s_short` | 1.853 | 8.991 | 7.869 | 9.711 | **10.386** |
| `to_s_integral` | 5.187 | 12.130 | 7.509 | **14.748** | 9.546 |
| `to_s_unit` | 0.858 | 9.866 | 5.464 | 10.045 | **11.999** |
| `to_s_wide` | 0.546 | 8.153 | 3.712 | 9.996 | **10.362** |
| `to_s_subnormal` | 0.475 | 9.552 | 3.884 | **11.793** | 11.608 |
| `to_f_short` | 15.519 | 14.114 | 14.017 | 15.757 | **15.767** |
| `to_f_integral` | **16.153** | 14.090 | 12.434 | 15.383 | 15.345 |
| `to_f_unit` | 2.421 | 10.042 | **12.560** | 11.822 | 11.477 |
| `to_f_wide` | 1.444 | 8.424 | 9.455 | 9.952 | **10.340** |
| `to_f_long` | 1.768 | 7.617 | 0.812 | **8.806** | 8.739 |
| `to_f_subnormal` | 0.987 | 0.943 | 10.601 | **10.990** | 10.845 |
| `Float_unit` | 2.404 | 10.114 | 11.846 | 10.779 | **11.865** |
| `marshal_dump_unit` | 0.761 | 3.100 | 2.355 | **3.149** | 2.876 |
| `marshal_load_unit` | 1.674 | 3.481 | 2.128 | 3.601 | **4.076** |

| 列 | 使用したコミット |
|---|---|
| master | `488d853ac5`（コメント掲載時点の master） |
| #19309 | `97502a2f83`（掲載後の force-push 前） |
| #18373 | `f4e0139b75` |
| #20557 | `dfb5c582b9`（整数の高速化を含む） |
| Żmij | `2e3f871375`（PR #20561 のスタックバッファと #20557 のパーサーを含む） |

コメントには実測したコミット、マシン、コンパイラ、反復数が明記されていない。表には掲載時点の履歴から選んだ版と、YAML が例示する6回の設定を使った。

## 比較条件を揃えた5方式

`911edb3bc8` のベンチマーク用ブランチから作った**同じ Ruby 実行ファイル**を5列で使用した。プロセス起動時、乱数や文字列を作る前に `DtoaBenchmark.use_float_to_s(backend)` で引数0個の C メソッドを `Float#to_s` に設定する。全列で同じ `f.to_s` を呼び、同じ PR #20561 の整形処理、同じ PR #20557 のパーサーを使う。fpfmt の整数高速化も含む。Marshal は `Float#to_s` を呼ばないため、この計測用ビルドでは起動時に Marshal の桁生成関数を同じ方式に設定した。全方式に同じ Marshal 整形処理と呼び出し側の桁バッファを使い、Gay が確保した桁列は解放する。Żmij の PR 用ブランチでは Marshal がヒープバッファ API を使う。[起動時の選択](select.rb)・[Marshal の変換関数](matched_digits.c)・[一時ビルドの作成](build-matched.py)

| 項目 | Gay | Schubfach | fpfmt #20557 | fpconv | Żmij |
|---|---:|---:|---:|---:|---:|
| `to_s_short` | 1.875 | 9.128 | 9.452 | 9.948 | **10.405** |
| `to_s_integral` | 5.638 | 13.718 | **14.337** | 9.579 | 9.285 |
| `to_s_unit` | 0.921 | 9.898 | 9.809 | 8.516 | **11.405** |
| `to_s_wide` | 0.593 | 8.889 | 9.011 | 7.188 | **10.096** |
| `to_s_subnormal` | 0.511 | 9.829 | 10.864 | 7.939 | **12.861** |
| `to_f_short` | **15.717** | 15.693 | 15.408 | 15.421 | 15.471 |
| `to_f_integral` | 15.199 | 15.186 | 15.224 | 15.419 | **15.451** |
| `to_f_unit` | 11.546 | **11.647** | 11.539 | 11.598 | 11.538 |
| `to_f_wide` | 9.329 | **9.637** | 9.569 | 9.550 | 9.495 |
| `to_f_long` | 8.372 | **8.519** | 8.393 | 8.247 | 8.385 |
| `to_f_subnormal` | 10.809 | **10.975** | 10.690 | 10.791 | 10.701 |
| `Float_unit` | 10.965 | **11.060** | 10.908 | 10.909 | 11.018 |
| `marshal_dump_unit` | 0.761 | 3.152 | 3.100 | 2.943 | **3.212** |
| `marshal_load_unit` | 4.003 | **4.016** | 3.999 | 3.949 | 3.976 |

2表とも元の YAML をそのまま実行した。各 Ruby が自分の `to_s` で文字列を作り、その文字列を `to_f` に渡す。各入力の数値ビット列は全列で一致した。共通条件の表では fpconv の `wide` で1,000件中2件の表記が異なり、`to_f_wide` にはその2件を含む各方式自身の出力が入る。この2件も読み戻した binary64 のビットは一致した。読み込み8項目のパーサーは共通であり、速度差は各方式固有のパース性能を表さない。計測区間外で各方式の C メソッドが1,000値に対して1,000回呼ばれたこと、各方式の比較用メソッドと結果が一致することも確認した。[入力・出力の検証](verification.json)

## 以前の混合170万値での実際の Float#to_s

同じ差し替え機構で、[以前の混合入力](../2026-12-08-float-to-s-ips/README.ja.md)でも5方式すべてを `values.each {|value| value.to_s}` で測った。こちらは Float **1個**を1件とする。既存のワーカーで2周のウォームアップと GC.start を済ませ、CPU時間1.5秒以上まで繰り返し、実経過秒で割った。各方式7巡の中央値。各試行の入力は同じ1,700,000個。[ワーカーを呼ぶコード](mixed.rb)・[35試行の生データ](mixed-samples.jsonl)

| 方式 | 中央値（値/秒） | 最小〜最大（値/秒） |
|---|---:|---:|
| Żmij | 7,675,671 | 7,163,056〜7,853,852 |
| fpfmt #20557 | 7,451,971 | 7,178,591〜7,762,790 |
| Schubfach | 7,331,423 | 7,161,582〜7,715,594 |
| fpconv | 6,235,706 | 6,097,823〜6,329,542 |
| Gay | 800,201 | 763,088〜828,853 |

## 計測方法と再現

- 元の [float_conversion.yml](https://github.com/ruby/ruby/blob/97502a2f837460d1fcfe17e642fd3a50916ae40f/benchmark/float_conversion.yml) の Git blob は `6b13314cb90b2e272ea98ae81a8fee1c61b7acfc`。標準の乱数器に `srand(42)` を設定し、短い小数、整数値の Float、単位区間、広い指数範囲、非正規数を各1,000個生成する。`long` は単位区間の値を小数点以下25桁に整形した文字列。
- macOS 26.7.3 arm64、AC電源、Apple Clang 21.0.0、`-O3 -fno-fast-math`。全ビルドで YJIT と ZJIT を無効にし、起動した各バイナリの JIT 状態を検証した。各バイナリの SHA-256 は検証結果にある。#18373 の古い configure は SDK にある macOS 27 用の `pipe2` を検出するため、`ac_cv_func_pipe2=no` を指定し、macOS 26 で利用可能な `pipe` を使った。
- Ruby 本体指定の [benchmark_driver v0.16.3](https://github.com/benchmark-driver/benchmark-driver/tree/v0.16.3) の標準 ips runner に `--repeat-count 6 --repeat-result best` を渡した。各表の先頭の Ruby で項目ごとに目標3秒の反復数を校正し、残りの列にも同じ反復数を使った。各プロセスで入力を準備し、単調時計で測った経過時間から空の外側ループの時間を差し引く。2つの表も各試行も順番に実行した。

macOS arm64 で次の手順を使える。`repo` は上表のコミットと `911edb3bc8` を持つローカルの Ruby リポジトリ、`suite` はこのディレクトリの絶対パスを指定する。コメントの版を参照するには、固定した SHA を ruby/ruby から取得する。作業先は空のディレクトリを指定する。

```sh
work=$(mktemp -d)
export BASERUBY=/path/to/ruby-4.0.5/bin/ruby
git -C "$repo" fetch --no-tags https://github.com/ruby/ruby.git \
    97502a2f837460d1fcfe17e642fd3a50916ae40f \
    f4e0139b758c4fe67ef4cd20e1fc1c00ef6515ce \
    dfb5c582b9cdb176179fe5e88989b429a4646c94
sh "$suite/build-native.sh" "$repo" "$work"
python3 "$suite/build-matched.py" "$repo" "$work"
"$BASERUBY" "$suite/run.rb" "$work" /path/to/benchmark-driver-0.16.3/exe/benchmark-driver
```

混合170万値の追加計測には、同じビルドディレクトリで `make -j8 enc`、`make -f ext/configure-ext.mk srcdir="$work/src-switch" ext/json/exts.mk`、`make -C ext/json/parser`、`make -C ext/json/generator` を実行し、`"$BASERUBY" "$suite/mixed.rb" "$work" /path/to/dtoa-data` を実行する。

計測コードと6試行の取り出しは [run.rb](run.rb)、計測区間外の入力検証は [fixtures.rb](fixtures.rb) にある。再実行すると `$work/results-final` に各試行の CSV、両方の benchmark_driver の記録、検証結果ができる。
