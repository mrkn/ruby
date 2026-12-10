# 直接 String を生成する変更の検証

変更は Red → Green → Refactor の順に進めた。以前の置換変更に対する検証は
[前回の記録](../2026-11-10/VALIDATION.md) を参照。

1. Ruby の既存出力から独立した期待値を使い、直接 writer のテストを追加した。
   境界値、指数表記の切替、負のゼロ、非正規化数、Inf・NaN などを含む。
   `Bug::Float.zmij_to_s` が未実装で失敗したことを
   [red-direct-writer.log](red-direct-writer.log) に保存した。
2. Żmij の writer に Ruby の表記規則を適用する分岐を実装し、テストが通った。
   [green-direct-writer.log](green-direct-writer.log) は1テスト・44 assertions。
   上流 API の表記は変更していない。コミット `3103d57929`。
3. 本体の呼出しを変える前に、直接 writer と従来の `Float#to_s` を1,799,958件で比較し、
   出力が一致した。[記録](direct-vs-legacy.log) と [検証コード](verify_legacy.rb)。
   この比較は `3103d57929` 相当のソースで実行した。
4. `Float#to_s` を直接 writer → `rb_usascii_str_new` の経路へリファクタリングした。
   完成文字列を数字列へ戻す処理と数字列のヒープ確保を除いた。コミット `c1f6bf41e7`。
   `sprintf` と Marshal が使う精度指定・数字列 API は今回変更していない。
5. 比較用メソッドにも Ruby の表記と最終 String 生成までを要求するテストを追加し、
   未実装の `dtoa_to_s` で失敗したことを確認した。
   [red-matched-string.log](red-matched-string.log)。
   4方式を同じ引数形式・64バイトのスタックバッファ・同じ String コンストラクタで実装した。
   各方式を1,000回呼ぶ回帰テストで、Ruby オブジェクトの確保数が1,000個であることも確認した。
   比較経路のコミットは `4d2e772837`、YAML と検証コードは `190c520009`。

最終の置換バイナリ `c1f6bf41e7` で、コアテスト全件と仕様の検査が成功した。
実装段階の対象テストと sanitizer の結果も含めて、以下にまとめた。

| 検査 | 結果 | 記録 |
|---|---|---|
| 直接 writer 実装時（`3103d57929`）の Float・sprintf・Marshal 対象テスト | 738 tests, 62,461 assertions, 0 failures/errors | [core-targeted.log](core-targeted.log) |
| `test/ruby` と Float 拡張の全件 | 11,361 tests, 5,480,870 assertions, 0 failures/errors, 83 skips | [core-all.log](core-all.log) |
| Float と Kernel#sprintf の仕様 | 433 examples, 1,880 expectations, 0 failures/errors | [spec.log](spec.log) |
| ASan／UBSan：通常の NEON 経路 | 100,000件成功 | [sanitize.log](sanitize.log) |
| ASan／UBSan：`ZMIJ_USE_SIMD=0` | 100,000件成功 | [sanitize.log](sanitize.log) |

ASan／UBSan は [C harness](sanitize.c) で直接 writer の最小34バイトバッファを検査した。
境界値とランダムな double を用い、有限値のビット単位の往復変換と NaN の表記を確認した。
元の API の出力も、変更前の上流 Żmij と全件で一致した。
Ruby 本体全体を sanitizer 付きで実行した検査ではない。

計測した比較バイナリ `190c520009` でも、Float 拡張の408 tests・2,229 assertions が成功した。
[matched-string-tests.log](matched-string-tests.log)。
リークしたグローバルシンボルはない。[symbols.log](symbols.log)。
ビルド時の lldb によるカーネル情報取得には OS の制限による警告が出ているが、
シンボル検査は `Checking leaked global symbols...none` で終了した。

4方式それぞれについて、1,801,866件で Ruby の表記、US-ASCII、ビット単位の往復変換を確認した。
Gay・Żmij・Schubfach の出力は全件一致した。
Grisu2 の出力が Gay と異なる件数は3,330件で、例も [verification.json](verification.json) に保存した。
期待値へのフォールバックは行っていない。

対象テストの正しい実行コマンドは次のとおり。

```sh
make -C build-benchmark -j8 test-all TESTS='../test/-ext-/float' TESTOPTS='-j4'
build-benchmark/ruby --disable-gems -Ilib -Ibuild-benchmark/.ext/common \
  -Ibuild-benchmark/.ext/arm64-darwin25 -Ibenchmark/lib benchmark/dtoa_strings_verify.rb
```

最終確認の初回は `TESTS='-ext-/float'` を指定し、先頭ハイフンがオプションとして解釈されたため
全スイートが起動した。この実行は停止し、上記の正しい指定でやり直した。
未完の実行を検証成功の件数に含めず、性能計測も停止・再検証後に開始した。
保存したログは行末の空白を除去している。
