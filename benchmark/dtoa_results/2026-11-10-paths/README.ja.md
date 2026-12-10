# Float#to_s の経路差の調査と再計測

前回の「実際の Float#to_s では同程度」という説明を訂正します。計測時間と GC の初期状態がそろっておらず、比較用メソッドも実際の受信メソッドとは処理が異なっていました。条件をそろえた再計測では、Żmij の中央値が PR 版より小さくなりました。

原因として確認した点は次の3つです。

1. benchmark-driver v0.16.3 の IPS runner は、先頭の実行ファイルで反復数を決め、全実行ファイルで共有します。前回は master を先頭にしたため、公開 API の Żmij・PR 版も1周だけになっていました。一方、同一バイナリの比較用メソッドは、各ジョブが個別に反復数を決めていました。
2. driver の warmup は別プロセスです。計測用プロセスでは、入力を読んだ直後で、ヒープの確保状態もオブジェクトの世代も安定していません。1周だけではヒープ拡張と初回の GC の比重が大きくなり、複数周の平均と条件が変わります。
3. 比較用の `Bug::Float.*_to_s(value)` は1引数の C メソッドで、`NUM2DBL` を呼びます。本体の `Float#to_s` は0引数で、`RFLOAT_VALUE` をインライン展開します。また比較用 Schubfach は共通 formatter を使い、PR 本体は自前の整形処理を使います。String コンストラクタをそろえても、この呼出し・整形の差は残っていました。

前回の記録から読み取った計測条件は以下のとおりです。`--run-duration=3` はループ数を推定する目標値で、全実行ファイルを3秒ずつ計測する指定ではありません。

| 旧計測 | 入力の周回数 | 1反復の実測時間 |
|---|---:|---:|
| 同一バイナリ / Żmij helper | 17 | 3.021秒 |
| 同一バイナリ / Schubfach helper | 15 | 3.072秒 |
| 公開 API / Żmij | 1 | 0.221秒 |
| 公開 API / PR #19309 | 1 | 0.224秒 |

根拠は、driver の `lib/benchmark_driver/runner/ips.rb` の35〜43行と97〜110行、および前回の [strings_mixed.json](../2026-11-10-direct-strings/strings_mixed.json) と [public_to_s.json](../2026-11-10-direct-strings/public_to_s.json) です。

同じプロセスで初回とウォームアップ後を調べると、Żmij の GC 時間は初回1周で 19.31 ns/件、ウォームアップ後16周で 4.18 ns/件でした（各5反復の中央値）。ヒープのページ数は初回に639から974へ増え、その後の16周では974のままでした。この差は、数字の変換自体に追加された処理ではありません。[cold_and_warm.json](cold_and_warm.json) に実時間・CPU 時間・GC 時間・確保数を残しました。GC の観測だけで前回の差の全てを数値的に分解したわけではありません。

世代の変化も3反復で確認しました。初回1周の `old_objects` は全反復で656,327個から1,282,247個へ増え、世代の昇格が発生していました。ウォームアップ後16周では1,282,256個から1,282,260個という小さな変化でした。[cold_ages.json](cold_ages.json)。ヒープ拡張に加えて、この初回の走査・昇格を含む GC が短い計測に偏って入っていました。

再計測では、入力2周を計測外で変換してから `GC.start` を呼びました。公開 API は実行ファイルごとに独立して反復数を推定し、7回の測定で実行順を回転・反転しています。同一バイナリでは、PR の `numeric.c` の `flo_to_s` 本体を関数名以外は変えずに取り込み、両者とも `value.to_s` という0引数の呼出しで16周ずつ測りました。

公開 API の結果です。混合170万件、各7反復の中央値と最小〜最大、単位は ns/件です。

| 実装 | 中央値 | 範囲 |
|---|---:|---:|
| master / Gay dtoa | 1087.07 | 1021.11〜1384.93 |
| Żmij 置換版 | 92.71 | 85.13〜135.66 |
| PR #19309 | 114.46 | 104.39〜143.07 |

この条件での Żmij の速度比は PR 版の 1.23 倍でした。反復数は master が各1周、Żmij が13〜22周、PR 版が10〜15周です。master が1周なのは、その1周に約2秒かかるためです。速い2方式を1周に固定する問題は解消しています。

同じ Ruby バイナリで、実際の受信メソッド本体同士を比較した結果です（16周・7反復）。

| Float#to_s の本体 | 中央値（ns/件） | 範囲（ns/件） |
|---|---:|---:|
| Żmij | 78.96 | 74.39〜112.73 |
| PR #19309 / Schubfach | 113.59 | 94.57〜122.64 |

中央値の速度比は 1.44 倍です。さらに、同じプロセスで4経路の順序を入れ替えた12組の比較でも、Żmij が PR 本体より速かった組は 11 組で、組ごとの速度比の中央値は 1.30 倍でした。[paired.json](paired.json) に各組の実時間・CPU 時間・GC 時間を保存しました。

実行間のばらつきは大きく、公開 API の PR 版には古い Ruby 本体という差もあります。別プロセス・別手順の絶対値を差し引いて「その差が特定の処理のコスト」とは判断できません。今回の値も、この Mac と入力分布での結果です。CPU 周波数やコアへの割り当ての影響までは分離していません。

本体の生成コードを確認すると、Żmij は Float の取り出し、writer、`rb_usascii_str_new` 各1回という経路です。以前の文字列の再解析や数字列のヒープ確保は残っていません。writer の関数内で String まで作り、別フレームと double の受け渡しを除く試作も行いました。Red → Green で410テストが成功しましたが、順序を変えた12組では、現行時間 / 試作時間の中央値が 0.995 倍、速かった組と遅かった組が6組ずつでした。安定した改善を確認できなかったため、試作は採用せず、現行実装を維持しました。[試作パッチ](fused-trial.patch)、[全反復](fused_trial.json)、[生成コード](fused-trial-disassembly.txt) と [ビルド識別情報](fused-trial-binary.json) を保存しています。パッチは未適用です。

変更したのは比較用拡張と計測手順です。置換ブランチは引き続き `codex/replace-dtoa-with-zmij` の `c1f6bf41e7`、最終計測の比較バイナリは `codex/dtoa-benchmark` の `7457bf5e40` です。master・Żmij・PR の3バイナリは前回から変更していないことを SHA-256 で確認しました。現在の master ブランチや PR 用 worktree の checkout は移動していますが、計測には保存済みのバイナリを使いました。元の dtoa は残っており、PR は作成していません。

PR の受信メソッドを追加する際は、未実装で失敗する [Red](receiver-red.log) を確認し、実装後に [Green](receiver-green.log) を確認しました。最終バイナリの Float 拡張は409 tests・2,270 assertions が成功しました。[measured-tests.log](measured-tests.log)。取り込んだ PR の受信メソッドも1,801,866件で Gay dtoa と出力が一致し、US-ASCII とビット単位の往復変換が成功しています。[receiver-verification.json](receiver-verification.json) の `schubfach` は、この受信メソッドへ経路を置き換えて検査した項目です。

測定環境は Apple M4（32 GB）、macOS 26.7.2、Apple Clang 21、`-O3 -fno-fast-math`、YJIT・ZJIT 無効、AC 電源です。CPU の割り当てと周波数は OS に任せました。再現手順は次のとおりです。前回と同じデータ・ビルド設定を使います。

```sh
python3 benchmark/dtoa_results/2026-11-10-paths/run_public.py
sh benchmark/dtoa_results/2026-11-10-paths/run_same_binary.sh
python3 benchmark/dtoa_results/2026-11-10-paths/run_cold_probe.py
python3 benchmark/dtoa_results/2026-11-10-paths/summarize.py
```

YAML は [dtoa_public_steady.yml](../../dtoa_public_steady.yml) と [dtoa_paths.yml](../../dtoa_paths.yml)、環境・リビジョン・バイナリのハッシュは [environment.json](environment.json)、入力19ファイルの件数とハッシュは [input_metadata.json](input_metadata.json) です。全件を再照合しました。生データは [public_steady.json](public_steady.json) と [same_binary.json](same_binary.json)、集計は [timings.csv](timings.csv) と [summary.json](summary.json) にあります。試作の基点は `219ad22138` で、再現する場合は保存したパッチを `git apply --unidiff-zero` で適用してから、`RUBY_DTOA_INCLUDE_FUSED=1` を指定して paired script を実行します。通常の計測には試作の適用は不要です。
