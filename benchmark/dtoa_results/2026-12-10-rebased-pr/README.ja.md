# rebase 後の Żmij と各 PR の公開 API ベンチマーク

2026年12月10日、Żmij PR の先端 `e7d56f364c` を計測した。共通基点は、この PR の最初のコミットの親にあたる master `5ed82456e0`。元の各 PR をその Ruby 本体で実行した結果も収録した。[全50行の比較表](tables.md)・[中央値・最小値・最大値の CSV](summary.csv)・[全1,680標本の CSV](samples.csv)

## 共通基点での結果

各列は6試行の中央値。単位は百万値/秒で、値が大きいほど速い。

| 入力と操作 | Gay | #19309 | #18373 | #20557 | json.gem fpconv | Żmij |
|---|---:|---:|---:|---:|---:|---:|
| Float#to_s 混合170万件 | 1.28 | 12.05 | 10.49 | 12.62 | 9.56 | 13.85 |
| Float#to_s 整数値 | 8.00 | 20.39 | 14.41 | 23.74 | 15.44 | 21.84 |
| Marshal.dump 単位区間 | 1.12 | 4.66 | 4.14 | 4.90 | NA | 4.96 |
| Marshal.dump 整数値 | 4.05 | 5.89 | 4.73 | 6.03 | NA | 5.84 |
| sprintf("%.3g", f) 整数値 | 5.72 | 5.80 | 7.32 | 9.35 | NA | 6.09 |

170万件の混合入力の `Float#to_s` では、Żmij の中央値は #20557 の 1.10 倍だった。同じラウンドで Żmij が速かったのは6回中6回だった。`sprintf` の行は整数値の Float を有効3桁で出力する場合の速度を表す。

## 入力と計測区間

- 共通基点の表は6方式、元の PR の表は master と4つの PR を対象とした。各ラウンドで開始する方式を一つずらし、方式ごとに新しい Ruby プロセスを順に実行した。
- 各プロセスで乱数シードを42に固定した。各 Ruby が自分の `Float#to_s` でパース用文字列を作り、`Marshal.dump` で同じ Ruby の `Marshal.load` に渡すバイト列を作る。両方とも入力準備は計時前に行う。json.gem の Marshal と精度指定の sprintf は NA とした。
- 1,000値の各項目は1試行につき32周 × 8区間、計256,000回の API 呼び出し。各区間は GC を停止してから単調時計を読み、終了時刻を読んだ後で GC を戻す。入力準備とウォームアップは計時外。[ワークロード](../../dtoa_pr/workloads.rb)・[計時コード](../../dtoa_pr/timing.rb)
- `to_s_mixed` は1試行で混合入力170万件を1周する。桁数別の行には、6方式すべてが同じ有効桁数を出力した1,696,919件を振り分けた。残り3,081件も混合入力の行には含まれる。各行の速度は入力件数を計時区間の合計秒数で割った値。[入力件数・ハッシュ・実行ファイル](environment.json)

## ビルドと再現

Apple M4、メモリ32 GB、macOS 26.7.3、Apple Clang 21.0.0。全方式で C99、`-O3 -fno-fast-math` を使用し、YJIT と ZJIT を無効にした。6つの共通基点のビルドはすべて作り直した。各方式の `missing/strtod_uscale.c` の SHA-256 は `225ab99425a7a169abbbce4015b4747ec1ffe088585e334f56572926edb71a59`。#18373 と #20557 の共通基点のビルドでは、そのソースを別にコンパイルして `ruby_strtod` としてリンクした。12月8日の共通基点の #20557 は PR 同梱の読み込みコードを使い、一部の桁数カウンタが `long`、Żmij への移植版では `int64_t` だった。今回は #20557 でも他方式と同じソースを使った。

元の各 PR の表では、master は `5ed82456e0`、Żmij は `e7d56f364c` からビルドした。#19309、#18373、#20557 は12月8日の実行ファイルと SHA-256 が一致するものを再使用し、全方式を計測し直した。この表には各 Ruby 本体とパーサーの違いも含まれる。12月8日と今回は共通基点と master の版が異なる。[12月8日の結果](../2026-12-08-marshal-stack/README.ja.md)

再現にはベンチマーク用ブランチの `1201f24bad` の手順を使う。各候補のコミットと共通基点はビルドスクリプトに固定してある。[ビルド手順](../../dtoa_pr/README.md)・[ビルドスクリプト](../../dtoa_pr/build.sh)

```sh
repo=$(git rev-parse --show-toplevel)
suite="$repo/benchmark/dtoa_pr"
work=$(mktemp -d)
export BASERUBY=$(command -v ruby)
for name in gay schubfach pr18373 fpfmt fpconv zmij; do
    sh "$suite/build.sh" "$repo" "$work" "$name" || exit 1
done
for name in master pr19309 pr18373 pr20557 zmij; do
    sh "$suite/build.sh" "$repo" "$work" "native-$name" \
        --with-openssl-dir=/opt/homebrew/opt/openssl@3 \
        --with-libyaml-dir=/opt/homebrew/opt/libyaml \
        --with-gmp-dir=/opt/homebrew/opt/gmp || exit 1
done
python3 "$suite/run.py" "$work" "$work/results" --native
python3 "$suite/report.py" "$work/results"
```
