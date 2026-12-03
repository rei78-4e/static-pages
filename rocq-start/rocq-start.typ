#html.elem("link", attrs: (rel: "stylesheet", href: "../style.css"))

#set document(title: "Rocq ことはじめ")
#set page(paper: "a4", margin: (x: 22mm, y: 24mm), numbering: "1")
#set text(font: ("Noto Serif CJK JP",), size: 10.5pt, lang: "ja")
#set par(justify: true, leading: 0.85em, first-line-indent: 1em)
#set heading(numbering: "1.")
#show heading: set text(font: "Noto Sans CJK JP", weight: "bold")
#show heading.where(level: 1): it => {
  v(1.2em)
  it
  v(0.4em)
}
#show raw: set text(font: ("DejaVu Sans Mono", "Noto Sans CJK JP"), size: 9pt)
#show raw.where(block: true): it => block(
  width: 100%,
  fill: luma(245),
  stroke: (left: 2pt + rgb("#c26a2b")),
  inset: (x: 10pt, y: 8pt),
  radius: 2pt,
  it,
)
#show raw.where(block: false): it => box(
  fill: luma(240),
  inset: (x: 2pt),
  outset: (y: 2pt),
  radius: 1pt,
  it,
)

#let note(body) = block(
  width: 100%,
  fill: rgb("#fdf6ec"),
  inset: 10pt,
  radius: 3pt,
  [#text(font: "Noto Sans CJK JP", weight: "bold")[メモ]　#body],
)

#let tactic(name, desc) = [
  - #raw(name)：#desc
]

// ---------- 表紙 ----------
#align(center)[
  #v(2em)
  #text(font: "Noto Sans CJK JP", size: 24pt, weight: "bold")[Rocq ことはじめ]
  #v(0.3em)
  #text(size: 12pt)[関数を書き、性質を証明し、コードを取り出す]
  #v(1.5em)
]

#outline(indent: auto)

= Rocq とは

Rocq は定理証明支援系（proof assistant）です。1980 年代から Coq という名前で開発されてきましたが、2025 年のバージョン 9.0 で Rocq Prover に改名されました。古い資料では Coq と書かれていますが、同じものです。

Rocq の基盤は帰納的構成計算（Calculus of Inductive Constructions）という型理論です。この理論では次の対応が成り立ちます。これをカリー・ハワード対応と呼びます。

- 命題は型である。
- 証明はその型を持つ項（プログラム）である。
- 証明が正しいかどうかの確認は、型検査である。

したがって Rocq では、関数型言語としてプログラムを書くことと、そのプログラムについて定理を証明することを、同じ言語の中で行えます。証明が通ったプログラムは OCaml などに変換（extraction）して実行できます。

= 環境構築

== インストール

OCaml のパッケージマネージャ opam を使う方法が標準です。

```sh
opam install rocq-prover
```

Rocq 9 ではコマンド名が `rocq` にまとまり、ファイルのコンパイルは `rocq compile foo.v` で行います。旧名の `coqc` も引き続き使えます。

== エディタ

Rocq は 1 行ずつ証明を進め、そのたびに「いま何を示せばよいか」を見ながら書く言語です。対話的に実行できるエディタ環境が必須です。

- *Emacs*：Proof General を入れます。`C-c C-n` で 1 文進め、`C-c C-u` で 1 文戻し、`C-c RET` でカーソル位置まで実行します。補完や記号表示を強化する company-coq も併用できます。
- *VS Code*：拡張機能 VsRocq を入れます。
- *ブラウザ*：jsCoq を使うと、インストールせずに試せます。

#note[
  画面には「ゴール」と「仮定」が表示されます。ゴールは横線の下にある、これから示すべき命題です。仮定は横線の上にある、使ってよい事実です。証明とは、タクティク（tactic）という命令でゴールを変形していき、最後にゴールを無くす作業です。
]

= データ型と関数

== 列挙型

`Inductive` で新しい型を定義し、`match` で場合分けします。

```coq
Inductive day : Type :=
  | monday | tuesday | wednesday | thursday
  | friday | saturday | sunday.

Definition is_weekend (d : day) : bool :=
  match d with
  | saturday | sunday => true
  | _ => false
  end.

Compute is_weekend sunday.   (* = true : bool *)
```

`Compute` は式を評価して結果を表示します。

== 自然数と再帰

標準ライブラリの自然数 `nat` は、次のように定義されています。0 を表す `O` と、「1 つ後」を表す `S` の 2 つの構成子だけで自然数を表します。3 は `S (S (S O))` です。

```coq
Inductive nat : Type :=
  | O : nat
  | S : nat -> nat.
```

再帰関数は `Fixpoint` で定義します。

```coq
Fixpoint double (n : nat) : nat :=
  match n with
  | O => O
  | S n' => S (S (double n'))
  end.

Compute double 3.   (* = 6 : nat *)
```

Rocq の関数は必ず停止しなければなりません。`Fixpoint` では、再帰呼び出しの引数が元の引数より構造的に小さい（ここでは `n` に対して `n'`）ことを Rocq が自動で確認します。停止しない関数を許すと、どんな命題でも「証明」できてしまい、論理が壊れるからです。

= 最初の証明

== 計算だけで済む証明

```coq
Example weekend_sunday : is_weekend sunday = true.
Proof. simpl. reflexivity. Qed.
```

`Example` と `Theorem` と `Lemma` は名前が違うだけで、働きは同じです。`Proof.` から `Qed.` までが証明です。

- `simpl` はゴールの式を計算して簡単にします。ここではゴールが `true = true` になります。
- `reflexivity` は、両辺が同じ形の等式を示して終わらせます。

== 全称量化

```coq
Theorem plus_O_n : forall n : nat, 0 + n = n.
Proof.
  intros n.
  simpl.
  reflexivity.
Qed.
```

`intros n` は「任意の `n` を 1 つ取る」という操作です。ゴールの `forall n` が外れ、`n` が仮定に入ります。`+` は第 1 引数で場合分けして定義されているので、`0 + n` は `simpl` で `n` に計算されます。

= 場合分けと帰納法

== destruct

有限個の場合があるときは `destruct` で全部の場合を調べます。

```coq
Theorem weekend_or_not : forall d : day,
  is_weekend d = true \/ is_weekend d = false.
Proof.
  intros d.
  destruct d; simpl.
  all: (left; reflexivity) || (right; reflexivity).
Qed.
```

`destruct d` で 7 つの曜日ごとにゴールが分かれます。`;` は直前のタクティクで生じたすべてのゴールに次のタクティクを適用します。`all:` は残っているすべてのゴールに適用し、`t1 || t2` は `t1` が失敗したら `t2` を試します。

== induction

`n + 0 = n` は `simpl` では解けません。`+` は第 1 引数で場合分けしているので、第 1 引数が変数 `n` のままでは計算が進まないからです。この場合は数学的帰納法を使います。

```coq
Theorem plus_n_O : forall n : nat, n + 0 = n.
Proof.
  intros n.
  induction n as [| n' IH].
  - (* n = 0 の場合 *)
    reflexivity.
  - (* n = S n' の場合。IH : n' + 0 = n' *)
    simpl. rewrite IH. reflexivity.
Qed.
```

`induction n as [| n' IH]` で、ゴールは基底の場合と帰納段階の 2 つに分かれます。帰納段階では帰納法の仮定に `IH` と名前を付けています。`-` は分かれたゴールを 1 つずつ扱うための箇条書き記号です。

`rewrite IH` は、仮定 `IH : n' + 0 = n'` を使って、ゴール中の `n' + 0` を `n'` に書き換えます。

== 補題を積み上げる

加法の交換法則は、補題を 1 つ用意すると証明できます。

```coq
Theorem plus_n_Sm : forall n m : nat, S (n + m) = n + S m.
Proof.
  intros n m.
  induction n as [| n' IH].
  - reflexivity.
  - simpl. rewrite IH. reflexivity.
Qed.

Theorem plus_comm : forall n m : nat, n + m = m + n.
Proof.
  intros n m.
  induction n as [| n' IH].
  - simpl. rewrite plus_n_O. reflexivity.
  - simpl. rewrite IH. rewrite plus_n_Sm. reflexivity.
Qed.
```

一度証明した定理は、`rewrite` や `apply` でいつでも使えます。大きな定理は、このように小さな補題を積み上げて証明します。

= 論理

Rocq の命題は `Prop` 型の値です。論理結合子もすべて帰納型として定義されています。

== かつ・または

```coq
Theorem and_swap : forall P Q : Prop, P /\ Q -> Q /\ P.
Proof.
  intros P Q H.
  destruct H as [HP HQ].
  split.
  - exact HQ.
  - exact HP.
Qed.

Theorem or_swap : forall P Q : Prop, P \/ Q -> Q \/ P.
Proof.
  intros P Q [HP | HQ].
  - right. exact HP.
  - left. exact HQ.
Qed.
```

- 仮定にある `P /\ Q` は `destruct` で 2 つに分解します。ゴールにある `/\` は `split` で 2 つのゴールに分けます。
- 仮定にある `P \/ Q` は `destruct` で 2 つの場合に分けます。ゴールにある `\/` は `left` か `right` でどちらを示すか選びます。
- `intros P Q [HP | HQ]` のように、`intros` の中で直接分解することもできます。

== ならば・存在する

```coq
Theorem modus_ponens : forall P Q : Prop, (P -> Q) -> P -> Q.
Proof.
  intros P Q HPQ HP.
  apply HPQ.
  exact HP.
Qed.

Theorem exists_double : exists n : nat, double n = 6.
Proof.
  exists 3.
  reflexivity.
Qed.
```

`apply HPQ` は「`Q` を示すには `P` を示せばよい」とゴールを置き換えます。`exists 3` は、存在を示す具体的な値として 3 を与えます。

= リスト

標準ライブラリのリストを使い、リストを反転する関数を定義して性質を証明します。

```coq
Require Import List.
Import ListNotations.

Fixpoint my_rev {A : Type} (l : list A) : list A :=
  match l with
  | [] => []
  | x :: xs => my_rev xs ++ [x]
  end.

Compute my_rev [1; 2; 3].   (* = [3; 2; 1] *)
```

`{A : Type}` は暗黙の引数です。型 `A` は呼び出し時に Rocq が推論するので、書かなくて済みます。

「2 回反転すると元に戻る」ことを示すには、まず連結との関係を示す補題が必要です。

```coq
Theorem my_rev_app : forall (A : Type) (l1 l2 : list A),
  my_rev (l1 ++ l2) = my_rev l2 ++ my_rev l1.
Proof.
  intros A l1 l2.
  induction l1 as [| x xs IH].
  - simpl. rewrite app_nil_r. reflexivity.
  - simpl. rewrite IH. rewrite app_assoc. reflexivity.
Qed.

Theorem my_rev_involutive : forall (A : Type) (l : list A),
  my_rev (my_rev l) = l.
Proof.
  intros A l.
  induction l as [| x xs IH].
  - reflexivity.
  - simpl. rewrite my_rev_app. simpl. rewrite IH. reflexivity.
Qed.
```

`app_nil_r`（`l ++ [] = l`）と `app_assoc`（連結の結合法則）は標準ライブラリにある定理です。名前が分からないときは `Search` で探せます。

```coq
Search (_ ++ []).
Search ((_ ++ _) ++ _).
```

= 自動化

ここまでは 1 手ずつ証明を書きましたが、決まった種類の問題は自動で解けます。

```coq
Require Import Lia.

Theorem arith : forall n m : nat, n <= m -> 2 * n <= n + m.
Proof. intros. lia. Qed.

Theorem plus_comm' : forall n m : nat, n + m = m + n.
Proof. intros. lia. Qed.
```

`lia` は整数と自然数の線形算術（足し算、定数倍、不等式）を自動で解きます。先ほど帰納法で示した交換法則も 1 行で済みます。ほかに、仮定と既存の定理を組み合わせて探索する `auto` や `eauto` もあります。

ただし最初のうちは、自動化に頼らずに手で証明を書くことを勧めます。自動化が失敗したときに、何が足りないのかを判断できるようになるためです。

= コードを取り出す

証明済みの関数は、OCaml や Haskell のコードとして取り出せます。

```coq
Require Extraction.
Extraction Language OCaml.
Extraction "rev.ml" my_rev.
```

生成される `rev.ml` は次のとおりです。

```ocaml
let rec app l m =
  match l with
  | Nil -> m
  | Cons (a, l1) -> Cons (a, (app l1 m))

let rec my_rev = function
| Nil -> Nil
| Cons (x, xs) -> app (my_rev xs) (Cons (x, Nil))
```

証明（`Prop` に属する部分）は実行時に不要なので消され、計算の部分だけが残ります。検証済み C コンパイラの CompCert は、この方法で作られています。

= よく使うタクティク

#tactic("intros x y H", [ゴールの `forall` や `->` の左側を仮定に移す。])
#tactic("simpl", [ゴールを計算して簡単にする。])
#tactic("reflexivity", [両辺が同じ等式を示して終わる。])
#tactic("rewrite H", [等式 `H` の左辺をゴール中で右辺に書き換える。逆向きは `rewrite <- H`。])
#tactic("apply H", [`H` の結論とゴールを照合し、`H` の前提を新しいゴールにする。])
#tactic("exact H", [仮定 `H` そのものがゴールであるときに終わらせる。])
#tactic("destruct x", [値や仮定を構成子ごとに場合分けする。])
#tactic("induction n", [帰納法を使う。])
#tactic("split", [ゴールの `/\` を 2 つのゴールに分ける。])
#tactic("left / right", [ゴールの `\/` のどちらを示すか選ぶ。])
#tactic("exists v", [ゴールの `exists` に具体的な値 `v` を与える。])
#tactic("lia", [線形算術を自動で解く。])
#tactic("auto", [仮定と既存の定理を探索して自動で解く。])

#v(0.5em)
証明中に使える確認用のコマンドもあります。

#tactic("Check e", [式 `e` の型を表示する。])
#tactic("Print f", [定義 `f` の中身を表示する。])
#tactic("Search pat", [パターン `pat` に合う定理を探す。])

= 次に読むもの

- *Software Foundations*（Pierce ほか）：無料で公開されている教科書です。第 1 巻 Logical Foundations が、本資料の内容をずっと丁寧に扱っています。演習問題が多く、最初の 1 冊に向いています。
- *Certified Programming with Dependent Types*（Chlipala）：依存型を使ったプログラミングと、証明の自動化を深く扱っています。
- *Programs and Proofs*（Sergey）：プログラム検証、とくに分離論理を扱っています。
- *Rocq 公式リファレンスマニュアル*：タクティクやコマンドの正確な仕様を調べるときに使います。
