# 証明の再実行とコードの索引

## Lean の証明を検査する

この PR の checkout と、`elan` で `lean-toolchain` を選べる環境を使う。リポジトリのルートから次を実行する。`lake exe cache get` は mathlib のビルド済み依存物を取得する。

```sh
cd doc/contributing/marshal-float/proof
lake exe cache get
lake build
lake env lean MarshalFloat.lean
lake env leanchecker --fresh MarshalFloat
```

`lake build` は同梱の141モジュールを含むプロジェクトをビルドする。`lean MarshalFloat.lean` は主要5定理が依存する公理を表示する。今回の出力はすべて `propext`、`Classical.choice`、`Quot.sound` だった。最後のコマンドはインポート先を含めて独立のカーネルで再検査し、成功時に終了コード0を返す。使用した版は Lean 4.36.0、mathlib `fc4f59e577fe` である。[入口の Lean ファイル](proof/MarshalFloat.lean)・[依存関係の固定](proof/lake-manifest.json)・[実行結果](checks/evidence/verification.json)

## Ruby の関数から定理を引く

| 対象 | Lean の定理・前提 | 実装との対応を確認する箇所 |
| --- | --- | --- |
| `w_float` が書く単独の Float レコード | [`all_adapter_bytes`](proof/DumpBytes.lean) は全64ビット入力を扱う。 | [呼び出しと共通処理の IR](checks/writer_frame_ir.py)、[返却文字列の140契約](checks/evidence/saw-frame.json) |
| 旧 `ruby_dtoa` の桁と終端 | [`old_record`](proof/FinalRecord.lean)、[桁反復](proof/LoopImage.lean)、[2 の冪の全数評価](proof/AllPowers.lean) | [旧バージョンの IR との対応](checks/gay_primitives_ir.py)、[末尾の9を繰り上げる170契約](checks/saw_carry.py) |
| `ruby_zmij_shortest_digits` と整数専用経路 | [係数と指数](proof/PairEquality.lean)、[一時バッファの終端](proof/BufferEnd.lean) | [整数の判定と書き込み](checks/writer_integer_ir.py)、[係数・指数の表](checks/writer_tuple_ir.py)、[返す桁の範囲](checks/writer_span_ir.py) |
| master の全レコードを両版の `ruby_strtod` で読む | [`both_master_words`、`original_word`](proof/WireEquality.lean) は [`OldSites read`](proof/PairedReader.lean) を引数に取る。 | [旧実装の補正ループ](checks/old_site_ir.py)、[境界全数](checks/evidence/decimal-cells.json)、[オーバーフロー全数](checks/evidence/overflow-cells.json)、[新実装の走査](checks/reader_scan_ir.py)・[丸め演算と定数表](checks/reader_ssa.py) |
| `TYPE_FLOAT` の読み込みと `load_mantissa` | [`standard_prefix`、`same_suffix`、`both_187`](proof/HistoricalEquality.lean) が十進部の停止位置とバイナリ末尾を結ぶ。 | [C の呼び出し、保存・復元の検査](checks/legacy_tail_ir.py)、[歴史的な書き出し関数で作った実例](checks/historical_records.py) |
| 2010年の長い整数表記 | [`both_padded`](proof/PaddedReader.lean) の前提は `PaddedSites`、丸めに使うビット、丸め区間の尺度の一致。 | [旧 reader の多倍長整数と新 reader の先頭19桁](checks/historical_fixed.py)、[境界346,212レコード](checks/evidence/historical-fixed.json) |

上流の Żmij 証明をもとにした `Core.lean`、`Zmij.lean` には MIT ライセンスを同梱した。今回の表引きと上流の違いは `Headroom.lean` で扱う。[上流のソース](https://github.com/vitaut/zmij/tree/4a9737df2d5d42b7ae4941c7336429bc63c330d4/test)・[ライセンス](proof/LICENSE)・[中間積のシフト](proof/Headroom.lean)

## C 実装との照合を再現する

比較には両端と、中間の変更を検査するための2版を使う。

| ディレクトリ名 | 固定コミット | 検証での役割 |
| --- | --- | --- |
| `base` | `86ff446e403d112211e268848875e851044ab21f` | master の書き出しと読み込み |
| `conversion` | `53613ad77ef65796fdfaaa0e526cb921ec7dec48` | 整数専用の書き出しと新しい `ruby_strtod` を含む版 |
| `formatter` | `ac78debea573936cd25771613d23db47dbbea01c` | `sprintf` のバッファへの直接書き込みを追加した版 |
| `tip` | `74f78e00cbc09baa50bfa98f7b64a0cd8046ea20` | `ruby_strtod` の厳密比較の変更を含む Żmij ブランチ先端 |

以下は Apple Silicon、Apple Clang 21.0.0 (`clang-2100.3.34.2`)、macOS SDK 27.0 で実行した手順である。C の通常ビルドは C99、`-O3 -fno-fast-math`。LLVM の読み込み演算を関数ごとに検査する箇所では `-O1 -fno-inline` も使う。Ruby のビルド用に Autoconf と既存の Ruby を用意する。ここでは Ruby 4.0.5 を `baseruby` に指定した。[ビルドと検証器の版](checks/evidence/verification.json)・[IR を出力する Make ターゲット](checks/units.mk)

履歴を含む checkout のルートで実行する。古いタグに加え、以前の C 検証で固定した Żmij コミットを取得する。そのときの master `11f224ae615f` は比較元の履歴にある。

```sh
repo=$(git rev-parse --show-toplevel)
cd "$repo"
git fetch --tags https://github.com/ruby/ruby.git
git fetch --no-tags https://github.com/mrkn/ruby.git 2cc5ed8c38e374322df2bd4aa0525b2c9072ee60

work=$(mktemp -d)
checks="$repo/doc/contributing/marshal-float/checks"
baseruby=$(command -v ruby)
"$baseruby" -v

build_ruby() (
    set -e
    dest="$work/$1"
    mkdir -p "$dest/src" "$dest/build"
    git -C "$repo" archive -o "$dest/source.tar" "$2"
    tar -xf "$dest/source.tar" -C "$dest/src"
    cd "$dest/src"
    ./autogen.sh
    cd "$dest/build"
    ../src/configure --with-baseruby="$baseruby" --disable-install-doc \
        --disable-yjit --disable-zjit --disable-dtrace 'CC=clang -std=c99' \
        ac_cv_prog_cc_c23=no ac_cv_prog_cc_c11=no
    make -j4 miniruby ruby
)
build_ruby base       86ff446e403d112211e268848875e851044ab21f
build_ruby conversion 53613ad77ef65796fdfaaa0e526cb921ec7dec48
build_ruby formatter  ac78debea573936cd25771613d23db47dbbea01c
build_ruby tip        74f78e00cbc09baa50bfa98f7b64a0cd8046ea20
```

### Ruby 1.8.7 の書き出しを再現する

公式配布物の SHA-256 を確認してから、arm64 を識別できる GNU libtool の `config.guess`、`config.sub` を使う。ここでは Homebrew の libtool を使った。この手順は当時の `marshal.c` をそのままビルドする。[Ruby 1.8.7-p374 の配布元とチェックサム](https://www.ruby-lang.org/en/news/2013/06/27/ruby-1-8-7-p374-is-released/)

```sh
(
    set -e
    cd "$work"
    curl -fsSLO https://cache.ruby-lang.org/pub/ruby/1.8/ruby-1.8.7-p374.tar.bz2
    printf '%s  %s\n' b4e34703137f7bfb8761c4ea474f7438d6ccf440b3d35f39cc5e4d4e239c07e3 \
        ruby-1.8.7-p374.tar.bz2 | shasum -a 256 -c -
    tar -xjf ruby-1.8.7-p374.tar.bz2
    cd ruby-1.8.7-p374
    aux="$(brew --prefix libtool)/share/libtool/build-aux"
    cp "$aux/config.guess" "$aux/config.sub" .
    ./configure --disable-install-doc 'CC=clang -std=gnu89' \
        'CFLAGS=-O2 -Wno-implicit-function-declaration -Wno-int-conversion -Wno-incompatible-pointer-types'
    make -j4 miniruby
    ./miniruby -v
)
legacy="$work/ruby-1.8.7-p374/miniruby"
"$legacy" -e 'puts Marshal.dump(0.1).unpack("H*").first'
# 0408661b302e313030303030303030303030303030303100999a
```

### LLVM、全数照合、実行例

Python 3.10 以降と `z3-solver==4.15.4.0` を使う。この検証では Python 3.15.2 と、ソルバー同梱の SAW 1.6 を使った。展開した SAW の `bin` を `PATH` に追加しておく。[SAW 1.6 の配布物](https://github.com/GaloisInc/saw-script/releases/tag/v1.6)

```sh
cd "$repo"
python3 -m venv "$work/venv"
"$work/venv/bin/python" -m pip install 'z3-solver==4.15.4.0'
"$work/venv/bin/python" "$checks/replay.py" "$work" \
    --legacy-ruby "$legacy" --saw "$(command -v saw)"
```

成功すると `All requested checks passed.` と結果ディレクトリが表示される。`$work/results` に各検査の JSON、LLVM IR、SAW の契約とログが残る。`--saw` を省くと、共通の IR のハッシュを既存の検証記録と照合する。`--legacy-ruby` は、1.8.7 の実バイナリでサンプルを書き出す照合に使う。この引数を省いても、同梱の旧レコードと歴史的な C 関数で検査中に作った記録を読み込む。実行例とタグの分類は個別にも再現できる。[一括実行の入口](checks/replay.py)

```sh
"$work/venv/bin/python" "$checks/examples.py" \
    --base "$work/base/build/miniruby" --current "$work/tip/build/miniruby" \
    --legacy "$legacy" --out "$work/examples.json"
"$work/venv/bin/python" "$checks/writer_tags.py" --out "$work/writer-tags.json"
```

## 検証記録の読み方

- **数学的な全称命題**　Lean のカーネルが数字、指数、ビット列を変数とする定理を検査した。正規数の 2 の冪のように有限領域を個別に評価する箇所も、対象をすべて覆うことを定理に含めた。[書き出し](proof/DumpBytes.lean)・[読み込み](proof/WireEquality.lean)・[2 の冪](proof/AllPowers.lean)
- **実装との対応**　古い書き出し経路は、当時の LLVM 検証の記録を使う。今回の実行では旧 dtoa の到達可能な命令と定数、Żmij のアダプター、保存時の Lean ソース80個のハッシュを照合した。共通の文字列構築140契約と旧 dtoa の繰り上げ170契約は SAW でもう一度実行した。旧版の桁反復や多倍長演算で以前に検証したほかの契約は、固定 LLVM と保存済みの検証結果を介して今回のビルドに結び付けた。[固定版の検証記録](checks/evidence/writer-contracts.json)・[旧 IR との照合](checks/evidence/gay-primitives.json)・[アダプターの照合](checks/evidence/current-binding.json)
- **列挙によって閉じた領域**　十進入力の境界は全7,610,172組と全3,994,878組で戻り値・終了位置を確認した。長い整数の境界は全346,212レコードを各版で読み込んだ。これらの件数にはそれぞれ列挙条件がある。[境界の式](proof/EdgeCells.lean)・[二進指数の境界](checks/evidence/decimal-cells.json)・[オーバーフロー](checks/evidence/overflow-cells.json)・[長い整数](checks/evidence/historical-fixed.json)
- **回帰テスト**　2,098,942個の入力に対する実バイナリの dump と、各 reader での4,197,884回の load はサンプル照合である。保存した入力集合のハッシュと差分件数を確認できる。別の対照実験では、命令に一箇所ずつ誤りを入れた14件を検査器がすべて検出した。[サンプル照合](checks/evidence/sampled-cross-load.json)・[対照実験](checks/evidence/controls.json)

参照用の `gay.ll` は固定した旧 `util.c` のビットコードをテキスト化したもの。モジュール名のコメントとデバッグ情報内のローカルパスを置き換えた。[元のビットコードと公開テキストのハッシュ](checks/reference/source.json)・[CRuby と dtoa の著作権表示](checks/reference/NOTICE)
