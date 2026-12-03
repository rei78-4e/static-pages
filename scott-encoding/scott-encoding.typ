#html.elem("link", attrs: (rel: "stylesheet", href: "../style.css"))

// Scott 符号化ことはじめ
#set document(title: "Scott 符号化ことはじめ")
#set page(paper: "a4", margin: (x: 2.2cm, y: 2.4cm), numbering: "1")
#set text(lang: "ja", font: ("Libertinus Serif", "Noto Serif CJK JP"), size: 10.5pt)
#set par(justify: true, leading: 0.85em, first-line-indent: (amount: 1em, all: false))
#set heading(numbering: "1.1")
#show heading: set text(font: ("Libertinus Serif", "Noto Sans CJK JP"))
#show heading.where(level: 1): it => { v(0.8em); it; v(0.3em) }
#show raw: set text(font: ("DejaVu Sans Mono", "Noto Sans CJK JP"), size: 9pt)
#show raw.where(block: true): block.with(fill: luma(246), inset: 9pt, radius: 4pt, width: 100%)
#show strong: set text(font: ("Libertinus Serif", "Noto Sans CJK JP"))

// 記法
#let rd = $attach(arrow.r.long, br: beta)$
#let rds = $attach(arrow.r.long, br: beta, tr: *)$
#let defbox(title, body) = block(
  fill: rgb("#eef4fb"), stroke: (left: 3pt + rgb("#3b6ea8")),
  inset: 10pt, width: 100%, breakable: true,
)[#text(font: "Noto Sans CJK JP", weight: "bold")[#title] #parbreak() #body]
#let note(body) = block(
  fill: rgb("#fbf6e9"), stroke: (left: 3pt + rgb("#c79a2e")),
  inset: 10pt, width: 100%, breakable: true,
)[#body]

#align(center)[
  #text(size: 20pt, font: "Noto Sans CJK JP", weight: "bold")[Scott 符号化ことはじめ]
  #v(0.2em)
  #text(size: 11pt)[データを「場合分けそのもの」として表す]
]
#v(1em)

#outline(depth: 1, title: [目次])

= この文書について

λ計算には数もリストも真偽値もありません。あるのは「関数」と「関数適用」だけです。それでも, 関数だけを使ってデータを表す方法がいくつか知られています。有名なのは Church 符号化ですが, この文書ではもう一つの方法である *Scott 符号化* を扱います。

進め方は「具体例が先, 一般論が後」です。真偽値, Maybe, 自然数, リストの順に実際に手を動かし, 最後に型の話をします。前提知識は「関数を値として扱うプログラミング言語を少し触ったことがある」程度で十分です。

= 準備：λ計算を 5 分で

λ計算の項は次の 3 種類だけです。

- 変数：$x$
- 関数（λ抽象）：$lambda x. M$ は「引数 $x$ を受け取って $M$ を返す関数」。JavaScript の `x => M` と同じです。
- 適用：$M space N$ は「関数 $M$ に $N$ を渡す」。JavaScript の `M(N)` です。

計算規則は *β簡約* 一つだけです。関数に引数を渡したら, 本体中の仮引数を実引数で置き換えます。

$ (lambda x. M) space N quad rd quad M[x := N] $

例えば $(lambda x. x) space y rd y$ です。何ステップかの β簡約をまとめて $rds$ と書きます。

省略記法として, $lambda x. lambda y. M$ を $lambda x space y. M$ と書き, 適用は左結合 $M space N space P = (M space N) space P$ とします。つまり複数引数の関数は「1 引数関数を返す関数」です（カリー化）。

= 最初の例：真偽値

「真偽値とは何か」を, 中身ではなく *使い方* から考えます。真偽値の使い道は, 結局のところ `if b then x else y` の形で「2 つのうちどちらかを選ぶ」ことです。

そこで, 真偽値そのものを「2 つの選択肢を受け取って片方を返す関数」にしてしまいます。

#defbox[Scott 符号化の真偽値][
  $ "true" &= lambda t space f. space t \
    "false" &= lambda t space f. space f $
]

`if` 文はもう必要ありません。真偽値に 2 つの選択肢をそのまま渡せばよいからです。

$ "true" space x space y = (lambda t space f. space t) space x space y quad rds quad x $
$ "false" space x space y = (lambda t space f. space f) space x space y quad rds quad y $

形式的に $"if" = lambda b space x space y. space b space x space y$ と定義しても, それは「$b$ に $x, y$ を渡す」だけです。*値がそれ自身の場合分けを知っている* というのが Scott 符号化の核心で, この先すべてこの考え方の繰り返しです。

否定は「true なら false を, false なら true を選ぶ」ので次のように書けます。

$ "not" = lambda b. space b space "false" space "true" $

= 中身を持つデータ：Maybe

次は「値があるかもしれないし, ないかもしれない」型です。Haskell では次のように定義されます。

```haskell
data Maybe a = Nothing | Just a
```

構成子（コンストラクタ）は 2 つです。`Nothing` は何も持たず, `Just` は値を 1 つ持ちます。これを使う側はパターンマッチで書きます。

```haskell
case m of
  Nothing -> n          -- 値がない場合の結果
  Just x  -> s x        -- 値 x がある場合の結果
```

真偽値と同じく「2 つの場合のどちらかを選ぶ」のですが, 今回は `Just` の場合に中身 `x` を相手に渡す必要があります。そこで, 2 つめの選択肢を「中身を受け取る関数」にします。

#defbox[Scott 符号化の Maybe][
  $ "nothing" &= lambda n space s. space n \
    "just" &= lambda x. space lambda n space s. space s space x $
]

`case m of { Nothing -> n; Just x -> s x }` は, 単に $m space n space s$ と書けます。

$ "just" space 5 space n space s quad rds quad s space 5 $

例えば「中身があれば取り出し, なければ既定値 $d$ を返す」関数は次の通りです。

$ "fromMaybe" = lambda d space m. space m space d space (lambda x. x) $

#note[
  *見えてきた規則*：構成子が $k$ 個あれば, 値は「$k$ 個の *ハンドラ*（場合ごとの処理）を受け取る関数」になる。$i$ 番目の構成子で作られた値は, $i$ 番目のハンドラに自分の中身を渡す。
]

= 本題：自然数

ここから Scott 符号化らしさがはっきりします。自然数を Peano 流に定義します。

```haskell
data Nat = Zero | Succ Nat    -- 0 か, 「ある自然数の次」
```

$3 = "Succ" ("Succ" ("Succ" "Zero"))$ です。注目してほしいのは, `Succ` の中身が *また Nat* だという点です。これを *再帰的なデータ型* と呼びます。

とはいえ, やることは Maybe と全く同じです。構成子が 2 つ, `Zero` は中身なし, `Succ` は中身 1 つ。

#defbox[Scott 自然数][
  $ "zero" &= lambda z space s. space z \
    "succ" &= lambda n. space lambda z space s. space s space n $
]

Maybe の定義と見比べてください。名前が違うだけで同じ形です。具体的な数を書き下すと次のようになります。

$ 0 &= lambda z space s. space z \
  1 &= lambda z space s. space s space 0 \
  2 &= lambda z space s. space s space 1 \
  3 &= lambda z space s. space s space 2 $

$n+1$ は「$s$ に $n$ を渡す関数」です。つまり各数は *1 つ前の数を握っている* わけです。

== 前者関数（1 を引く）

$n$ が 0 なら 0 を, $"succ" m$ なら $m$ を返したいとします。パターンマッチで書けば次の通りです。

```haskell
pred n = case n of
  Zero   -> Zero
  Succ m -> m
```

Scott 符号化では `case` は「値にハンドラを渡す」だけなので, そのまま書き写せます。

$ "pred" = lambda n. space n space "zero" space (lambda m. space m) $

確かめてみましょう。

$ "pred" space 3 rd 3 space "zero" space (lambda m. m)
  = (lambda z space s. space s space 2) space "zero" space (lambda m. m)
  rds (lambda m. m) space 2 rd 2 $

数の大きさに関係なく, 一定ステップで終わります。この「簡単さ」は当たり前に見えますが, 後で見るように Church 符号化では全く当たり前ではありません。

== ゼロ判定

$ "isZero" = lambda n. space n space "true" space (lambda m. space "false") $

`Succ` の場合は中身 $m$ を受け取りますが使わずに捨てています。

== 足し算：再帰が必要になる

足し算をパターンマッチで書くと, 自分自身を呼ぶ再帰関数になります。

```haskell
add Zero     n = n
add (Succ p) n = Succ (add p n)
```

これを素直に写すと次のようになります。

$ "add" = lambda m space n. space m space n space (lambda p. space "succ" space ("add" space p space n)) $

ところが右辺に $"add"$ 自身が現れています。λ計算の「定義」は単なる略記なので, このままでは循環しています。λ計算でこれを正当化するには *不動点コンビネータ* を使います。

$ Y = lambda f. space (lambda x. space f space (x space x)) space (lambda x. space f space (x space x)) $

$Y space F rds F space (Y space F)$ が成り立つので, 「自分自身を引数で受け取る版」を作って $Y$ に渡せば再帰関数が得られます。

$ "add" = Y space (lambda "self". space lambda m space n. space m space n space (lambda p. space "succ" space ("self" space p space n))) $

#note[
  *ポイント*：Scott 符号化は「1 段だけの場合分け」しか与えてくれない。データを最後まで辿る処理（足し算, 長さ, 合計など）には, 別途 *一般の再帰* が必要になる。これが Church 符号化との一番大きな違い（次節）。
]

= Church 符号化との比較

Church 符号化の自然数は次の通りです。

$ 0 &= lambda z space s. space z \
  1 &= lambda z space s. space s space z \
  2 &= lambda z space s. space s space (s space z) \
  3 &= lambda z space s. space s space (s space (s space z)) $

Church 数 $n$ は「$s$ を $n$ 回適用する」関数です。一方 Scott 数 $n$ は「$s$ に 1 つ前の数を 1 回渡す」関数です。

違いを $"Succ"$ のハンドラ $s$ が *何を受け取るか* で整理すると分かりやすくなります。

- *Church*：$s$ が受け取るのは「残りの部分を *処理し終えた結果*」。データ全体に対する畳み込み（fold）が最初から組み込まれている。
- *Scott*：$s$ が受け取るのは「残りの部分 *そのもの*」。場合分け（case）を 1 段だけ行う。

この違いから, 得意不得意がちょうど逆になります。

Church 符号化では足し算が再帰なしで書けます。$"add" = lambda m space n. space lambda z space s. space m space (n space z space s) space s$ です。一方で前者関数は難しく, 「ペアを使って 1 つずつずらしながら 0 から数え直す」という有名な技巧（Kleene の方法）が必要で, 計算量も $n$ に比例します。

Scott 符号化はその逆で, 前者関数やリストの `tail` のような「1 段剥がす」操作は一瞬ですが, 全体を辿る処理には $Y$ のような再帰の仕組みが別に要ります。

#note[
  *非再帰的なデータでは両者は一致する*：真偽値, Maybe, ペアのように中身が自分と同じ型を含まないデータでは, Church 符号化と Scott 符号化は全く同じ項になる。違いが出るのは自然数やリストのような *再帰的なデータ型* だけである。
]

= リスト

リストも同じ手順です。

```haskell
data List a = Nil | Cons a (List a)
```

#defbox[Scott リスト][
  $ "nil" &= lambda n space c. space n \
    "cons" &= lambda h space t. space lambda n space c. space c space h space t $
]

`Cons` の中身は 2 つ（先頭要素 $h$ と残り $t$）なので, ハンドラ $c$ には 2 引数を渡します。

$ "head" &= lambda l. space l space bot space (lambda h space t. space h) \
  "tail" &= lambda l. space l space "nil" space (lambda h space t. space t) $

（$bot$ は空リストの先頭を取ったときの「エラー」の代わりです。）`tail` が一定ステップで終わる点は自然数の `pred` と同じです。

全体を辿る `map` は再帰を使います（簡単のため $Y$ は省略して直接再帰で書きます）。

$ "map" = lambda f space l. space l space "nil" space (lambda h space t. space "cons" space (f space h) space ("map" space f space t)) $

= 一般化：どんなデータ型でも

ここまでの例から, 一般的な作り方が読み取れます。

#defbox[Scott 符号化の一般形][
  データ型が $k$ 個の構成子 $C_1, dots, C_k$ を持ち, $C_i$ が $m_i$ 個の引数をとるとする。このとき

  $ C_i = lambda x_1 dots x_(m_i). space lambda c_1 dots c_k. space c_i space x_1 dots x_(m_i) $

  とする。パターンマッチ
  $ "case" v "of" { C_1 space arrow(x) -> e_1; dots; C_k space arrow(x) -> e_k } $
  は
  $ v space (lambda arrow(x). e_1) space dots space (lambda arrow(x). e_k) $
  と書ける。
]

言葉で言えば「構成子 $C_i$ で作った値は, $k$ 個のハンドラを受け取り, $i$ 番目に自分の中身を渡す」です。真偽値は $m_1 = m_2 = 0$, Maybe は $m_1 = 0, m_2 = 1$, リストは $m_1 = 0, m_2 = 2$ の場合にあたります。

= 動かしてみる（JavaScript）

型のない λ計算はアロー関数でそのまま試せます。JavaScript は再帰関数を直接書けるので $Y$ は使っていません（JavaScript は引数を先に評価するため, 上の $Y$ をそのまま書くと無限ループします）。

```js
const tru  = t => f => t, fls = t => f => f;

const zero = z => s => z;
const succ = n => z => s => s(n);
const pred = n => n(zero)(m => m);
const isZero = n => n(tru)(_ => fls);
const add  = m => n => m(n)(p => succ(add(p)(n)));
const toInt = n => n(0)(p => 1 + toInt(p));   // 確認用

const two = succ(succ(zero)), three = succ(two);
console.log(toInt(pred(three)));          // 2
console.log(toInt(add(three)(two)));      // 5
console.log(isZero(zero)("yes")("no"));   // "yes"

const nil  = n => c => n;
const cons = h => t => n => c => c(h)(t);
const map  = f => l => l(nil)(h => t => cons(f(h))(map(f)(t)));
const toArray = l => l([])(h => t => [h, ...toArray(t)]);
console.log(toArray(map(x => x * 10)(cons(1)(cons(2)(cons(3)(nil))))));
// [10, 20, 30]
```

= 型をつけると何が起きるか

ここからが型理論の入口です。

== 非再帰的なデータは素直に型がつく

$"true" = lambda t space f. t$ の型を考えます。2 つの選択肢は同じ型 $r$ でなければならず, 結果も $r$ です。しかも $r$ は使う場面ごとに自由に選べてほしいので, 「すべての $r$ について」をつけます。

$ "Bool" = forall r. space r -> r -> r $

$forall r$ は「呼び出す側が好きな型を $r$ に入れてよい」という意味で, このような型を扱える体系を *System F*（多相λ計算）と呼びます。同様に

$ "Maybe" a = forall r. space r -> (a -> r) -> r $

です。ハンドラの型を並べて, 最後に共通の結果型 $r$ を返す, という形がそのまま型になっています。

== 自然数で問題が起きる

同じ要領で Scott 自然数の型を書いてみます。$"zero"$ のハンドラは $r$, $"succ"$ のハンドラは「1 つ前の自然数を受け取って $r$ を返す」ので

$ "Nat" = forall r. space r -> (#text(fill: rgb("#c0392b"))[$"Nat"$] -> r) -> r $

右辺に $"Nat"$ 自身が出てきてしまいました。これは「型の定義」ではなく「型についての方程式」です。System F にはこういう自己参照する型を書く手段がないので, *Scott 自然数は System F では型がつきません*。

解決策は, 型の体系に *再帰型* $mu$ を足すことです。$mu X. T$ は「方程式 $X = T$ の解となる型」を表します。

$ "Nat" = mu N. space forall r. space r -> (N -> r) -> r $

== Church 符号化と比べると

Church 自然数の型はこうです。

$ "Nat"_"Church" = forall r. space r -> (r -> r) -> r $

$"succ"$ のハンドラが受け取るのは「処理済みの結果」なので型は $r -> r$ になり, $"Nat"$ 自身は現れません。だから Church 符号化は System F だけで型がつきます。

まとめると次のような対応になっています。

- Church：畳み込みが組み込み → 自己参照不要 → System F で型がつく → ただし `pred` は遅く難しい
- Scott：1 段の場合分けのみ → 自己参照が必要 → 再帰型が要る → `pred` は速く簡単, ただし全体を辿るには一般の再帰が要る

== Haskell で書くと

Haskell の `newtype` は再帰型を許すので, Scott 自然数をそのまま書けます。$forall$ を型の内側に置くために `RankNTypes` 拡張を使います。

```haskell
{-# LANGUAGE RankNTypes #-}
newtype Nat = Nat { caseNat :: forall r. r -> (Nat -> r) -> r }

zero :: Nat
zero = Nat (\z _ -> z)

suc :: Nat -> Nat
suc n = Nat (\_ s -> s n)

pred' :: Nat -> Nat
pred' n = caseNat n zero id

add :: Nat -> Nat -> Nat
add m n = caseNat m n (\p -> suc (add p n))

toInt :: Nat -> Int
toInt n = caseNat n 0 (\p -> 1 + toInt p)
```

`newtype Nat = ...` の右辺に `Nat` が出てくるのが, まさに再帰型 $mu$ の役割を果たしています。また `add` や `toInt` が自分自身を呼んでいるのは, Haskell が一般の再帰を許しているからです。

= まとめ

- Scott 符号化では, データを「場合分けを受け取る関数」として表す。値は自分自身のパターンマッチを知っている。
- 構成子 $C_i$ の値は, $k$ 個のハンドラのうち $i$ 番目に中身を渡す。
- 前者関数や `tail` のような「1 段剥がす」操作は一定ステップで書ける。
- データ全体を辿る処理には一般の再帰（不動点コンビネータなど）が別に要る。
- 型をつけるには再帰型が必要で, System F だけでは足りない。Church 符号化はその逆の性質を持つ。

= 演習問題

+ Scott 真偽値で $"and"$ と $"or"$ を定義せよ。
+ `data Either a b = Left a | Right b` を Scott 符号化せよ。また, その型を $forall$ を使って書け。
+ Scott リストの長さを Scott 自然数で返す $"length"$ を定義せよ（再帰は直接書いてよい）。
+ Scott 自然数の掛け算 $"mul"$ を, $"add"$ を使って定義せよ。
+ Church 符号化のリストで $"tail"$ を書くのが難しい理由を, 「ハンドラが何を受け取るか」という観点で説明せよ。

#pagebreak()

= 解答例

+ $"and" = lambda a space b. space a space b space "false"$, $"or" = lambda a space b. space a space "true" space b$。\
  $a$ が true なら結果は $b$ 次第, false なら即 false, という場合分けをそのまま書いている。
+ $"left" = lambda x. space lambda l space r. space l space x$, $"right" = lambda y. space lambda l space r. space r space y$。\
  型は $"Either" a space b = forall r. space (a -> r) -> (b -> r) -> r$。中身が $"Either"$ 自身を含まないので再帰型は不要。
+ $"length" = lambda l. space l space "zero" space (lambda h space t. space "succ" space ("length" space t))$
+ $"mul" = lambda m space n. space m space "zero" space (lambda p. space "add" space n space ("mul" space p space n))$。\
  $(p+1) times n = n + p times n$ をそのまま書いている。
+ Church リストの $"cons"$ のハンドラが受け取るのは, 残りのリストそのものではなく「残りを畳み込んだ結果」である。残りのリストを取り出すには, 畳み込みの途中で「元のリスト」も一緒に作り直す必要があり, 自然数の $"pred"$ と同じくペアを使った技巧と, 長さに比例する時間がかかる。

= さらに学ぶために

- Wikipedia "Mogensen–Scott encoding"：一般形と, Mogensen による λ項そのものの符号化（自己解釈器への応用）。
- P. Koopman, R. Plasmeijer, J. M. Jansen, "Church Encoding of Data Types Considered Harmful for Implementations" (IFL 2014)：Church, Scott, Parigot 符号化を実装の観点から比較している。
- H. Geuvers, "The Church-Scott representation of inductive and coinductive data"：両者を統合する表現と, 型の観点からの整理。
- *Parigot 符号化*：ハンドラに「残りそのもの」と「残りの処理結果」の両方を渡す方式。Church と Scott の中間で, 両方の利点を持つ代わりにデータが大きくなる。
