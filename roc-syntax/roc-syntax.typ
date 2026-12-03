#html.elem("link", attrs: (rel: "stylesheet", href: "../style.css"))

#set page(paper: "a4", margin: 2cm, numbering: "1")
#set text(font: "Noto Serif CJK JP", size: 10pt, lang: "ja")
#set par(leading: 0.75em, justify: true)
#show heading: set block(above: 1.4em, below: 0.7em)

// Roc 用カスタムシンタックス定義 (Sublime Syntax 形式)
#let roc-syntax = bytes("
%YAML 1.2
---
name: Roc
file_extensions: [roc]
scope: source.roc
contexts:
  main:
    - match: '#.*$'
      scope: comment.line.number-sign.roc
    - match: '\"'
      scope: punctuation.definition.string.begin.roc
      push: string
    - match: '\\b(app|module|package|platform|imports|provides|exposes|packages|to|when|is|if|then|else|expect|dbg|import|as|crash|try)\\b'
      scope: keyword.control.roc
    - match: '\\b(Bool|Str|Num|U8|U16|U32|U64|U128|I8|I16|I32|I64|I128|F32|F64|Dec|Nat|List|Dict|Set|Result|Task)\\b'
      scope: storage.type.roc
    - match: '\\b[A-Z][A-Za-z0-9_]*\\b'
      scope: entity.name.type.roc
    - match: '\\b(0x[0-9a-fA-F_]+|0b[01_]+|[0-9][0-9_]*(\\.[0-9_]+)?([eE][+-]?[0-9_]+)?([uif](8|16|32|64|128)|dec|nat)?)\\b'
      scope: constant.numeric.roc
    - match: '\\b[a-z_][A-Za-z0-9_]*!(?=\\b|\\()'
      scope: entity.name.function.roc
    - match: '^\\s*[a-z_][A-Za-z0-9_]*(?=\\s*(:|=\\s*\\\\))'
      scope: entity.name.function.roc
    - match: '(\\|>|->|<-|\\\\|==|!=|<=|>=|&&|\\|\\||//|=|:|\\?|&|\\+|\\-|\\*|/|\\^|<|>)'
      scope: keyword.operator.roc
  string:
    - match: '\\\\\\([^)]*\\)|\\$\\{[^}]*\\}'
      scope: constant.character.escape.roc
    - match: '\\\\.'
      scope: constant.character.escape.roc
    - match: '\"'
      scope: punctuation.definition.string.end.roc
      pop: true
    - match: '[^\"\\\\$]+'
      scope: string.quoted.double.roc
    - match: '\\$'
      scope: string.quoted.double.roc
")

#set raw(syntaxes: roc-syntax)
#show raw: set text(font: ("Victor Mono", "Noto Sans Mono CJK JP"), size: 9pt)
#show raw.where(block: true): block.with(
  fill: luma(247),
  stroke: 0.5pt + luma(220),
  inset: (x: 10pt, y: 8pt),
  radius: 4pt,
  width: 100%,
  breakable: false,
)
#show raw.where(block: false): box.with(
  fill: luma(242),
  inset: (x: 3pt, y: 0pt),
  outset: (y: 2pt),
  radius: 2pt,
)

= Roc 言語 — 基礎構文とセマンティクス

Roc は *"Fast, Friendly, Functional"* を掲げる静的型付きの純粋関数型言語。
すべての値はイミュータブル（再代入不可）であり、強力な型推論（Hindley-Milner ベース）を備える。
また `null` や例外（Exception）を持たず、ランタイム環境を *Platform* として分離する独自の設計を持つ。

== 1. 値のバインディングと基本リテラル

束縛（定義）は `=` のみ。シャドーイング（同じ名前での再定義）や再代入は禁止されている。
インデントされたブロックを作ることで、ローカルな束縛を持てる。

```roc
x = 5
pi = 3.14_159dec            # Dec 型（64bit 固定小数点・10進演算用）
byte = 0xffu8               # 型サフィックス付き数値 (u8, i64, f64 など)
name = "Alice"
greeting = "Hi, \(name)!"   # 文字列補間

# ブロックスコープ（最後の式が全体の値になる）
area =
    r = 10
    r * r * 3
```

== 2. 関数（ラムダ）

関数はすべて無名関数（ラムダ）であり、`\` で定義する。これはギリシャ文字 `λ` の ASCII 表現。
関数呼び出しはカッコを使わず空白区切りで書く（複数の式を渡す場合はカッコで囲む）。

```roc
add = \a, b -> a + b
inc = \n -> n + 1

add 1 2            # => 3  （呼び出しは空白区切り）
inc (add 2 3)      # => 6  （引数が式のときはカッコで優先順位を明示）

# 複数行の関数とクロージャ
makeAdder = \base ->
    offset = base * 2
    \x -> x + offset
```

#table(
  columns: (auto, auto, 1fr),
  inset: 6pt,
  fill: (_, y) => if y == 0 { luma(240) },
  [*表記*], [*言語 / 体系*], [*特徴*],
  [`λx. x + 1`], [ラムダ計算], [関数抽象の原点],
  [`x => x + 1`], [JavaScript / TypeScript], [アロー関数],
  [`lambda x: x + 1`], [Python], [単一式のみ],
  [`\x -> x + 1`], [Roc / Elm / Haskell], [`\` で `λ` を表現、複数行ブロック対応],
)

== 3. パイプライン

`|>` 演算子は左辺の評価結果を、右辺の関数の*第1引数*として渡す。
ネストした関数呼び出しを左から右（上から下）へ直感的に記述できる。

```roc
total =
    [1, 2, 3, 4]
    |> List.keepIf (\n -> n % 2 == 0)   # List.keepIf [1, 2, 3, 4] (...) と同じ
    |> List.map (\n -> n * 10)          # => [20, 40]
    |> List.sum                         # => 60
```

== 4. データ構造

Roc の主要な複合データ型は *リスト*、*タプル*、*レコード*、*タグ* の4種類。

```roc
# 1. リスト（同一型の可変長コレクション）
nums = [1, 2, 3]
moreNums = [0, ..nums, 4]     # スプレッド構文による結合 => [0, 1, 2, 3, 4]

# 2. タプル（異なる型をまとめられる固定長コレクション）
pair = ("Roc", 2026)
lang = pair.0                 # インデックスでアクセス => "Roc"

# 3. レコード（名前付きフィールドの集合）
person = { name: "Bob", age: 30 }
person.name                   # => "Bob"

# 4. タグ（大文字始まりの識別子＋任意のペイロード）
ok = Ok 42
err = Err "failed"
color = Rgb 255 128 0         # 複数ペイロードも可
```

レコードの更新・フィールド省略記法・分割束縛（Destructuring）：

```roc
older = { person & age: 31 }                  # age だけ差し替えた新しいレコードを生成
createUser = \name, age -> { name, age }      # 同名変数ならフィールド値を省略可能
getName = \{ name, role ? "Guest" } -> name   # ? でオプショナルフィールドの既定値を指定
```

== 5. 制御構造とパターンマッチ

Roc には「文（statement）」がなく、すべてが値を返す「式（expression）」。

*if 式*（必ず `else` が必要で、両分岐の型は一致しなければならない）

```roc
describe = \n ->
    if n > 0 then
        "positive"
    else if n < 0 then
        "negative"
    else
        "zero"
```

*when 式（パターンマッチ）*（網羅性検査があり、全パターンの処理が必須）

```roc
classify = \x ->
    when x is
        0 | 1 -> "zero or one"          # | で複数パターンをまとめる
        n if n < 0 -> "negative"        # if ガード条件
        n -> Num.toStr n                # 変数束縛（キャッチオール）

# リストやタグの構造分解パターン
headOrZero = \list ->
    when list is
        [] -> 0
        [first, .. as rest] -> first + List.len rest
```

== 6. 型システムとタグユニオン

型推論によりアノテーションは省略可能だが、公開関数や複雑な型には明記するのが慣例。

```roc
# 具体的な数値型ではなく Num a とすると、整数・浮動小数点の両方に使える多相関数になる
add : Num a, Num a -> Num a
add = \a, b -> a + b

# 型エイリアス
Person : { name : Str, age : U8 }
```

*タグユニオン（構造的バリアント型）*

Roc では事前に `enum` 型を宣言しなくてもタグをそのまま使え、使われたタグの集合から `[Red, Green, Blue]` のような型が自動推論される（Structural Tag Union）。

```roc
# 事前定義なしでタグを返せる（型は [Red, Green, Hex Str] と推論される）
toHex : [Red, Green, Hex Str] -> Str
toHex = \color ->
    when color is
        Red -> "#ff0000"
        Green -> "#00ff00"
        Hex code -> code
```

== 7. エラーハンドリング（`Result` と `?` 演算子）

Roc には `null` や例外機構がない。失敗しうる処理は標準の `Result ok err`（実体は `[Ok ok, Err err]` のタグユニオン）を返す。
後置の `?` 演算子を使うと、`Ok` の中身を取り出し、`Err` の場合は即座に呼び出し元へ返せる。

```roc
parseAndAdd : Str, Str -> Result I64 [InvalidNumStr]
parseAndAdd = \aStr, bStr ->
    a = Str.toI64 aStr ?    # Err InvalidNumStr ならここで早期リターン
    b = Str.toI64 bStr ?
    Ok (a + b)
```

== 8. テストとデバッグ（`expect` / `dbg`）

単体テストは `expect` キーワードでソースコード内に直接記述でき、`roc test` で実行される。
`dbg` は式の値を出力しつつそのまま値を返すため、パイプラインの途中にも挿入できる。

```roc
double = \n -> n * 2

expect double 3 == 6
expect
    result = [1, 2, 3] |> dbg |> List.map double
    result == [2, 4, 6]
```

== 9. セマンティクスと設計の要点

- *完全なイミュータビリティと参照透過性* — すべての関数は純粋関数であり、同じ引数には常に同じ値を返す。
- *機会的インプレース更新（Opportunistic Mutation）* — 言語仕様上はすべて不変データだが、コンパイラが参照カウント（が 1 であること）を静的に解析し、安全ならメモリを再確保せずインプレースで書き換えるため高速に動作する。
- *構造的型付け（Structural Typing）* — レコードもタグユニオンも名前ではなく「構造」で型が決まるため、ボイラープレートな型宣言が不要。
- *網羅性検査（Exhaustiveness Checking）* — `when` 式でタグや値の取りこぼしがあるとコンパイルエラーになる。
- *Application と Platform の分離* — メモリ管理や I/O プリミティブは *Platform*（Rust・Zig・C などで実装）が担い、アプリケーションコードは Platform が提供する `Task`（効果付きの処理、`!` サフィックス関数）を組み合わせて副作用を記述する。

== 10. 最小のアプリケーションとモジュール

```roc
app [main] {
    pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.15.0/SlwdbJ-3GR7uBWQo6zlmYWNYOxnvo8r6YABXD-45UOw.tar.br",
}

import pf.Stdout

main =
    Stdout.line! "Hello, World!"
```

#line(length: 100%, stroke: 0.5pt + luma(180))

参考: #link("https://www.roc-lang.org")[roc-lang.org] / #link("https://www.roc-lang.org/tutorial")[Roc Tutorial]
