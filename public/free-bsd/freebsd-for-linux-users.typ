// Linuxユーザーのための FreeBSD 入門
// コンパイル: typst compile freebsd-for-linux-users.typ

#html.elem("link", attrs: (rel: "stylesheet", href: "../style.css"))

#set document(title: "Linuxユーザーのための FreeBSD 入門", date: datetime(
  year: 2026,
  month: 12,
  day: 12,
))
#set page(paper: "a4", margin: (x: 22mm, y: 24mm), numbering: "1")
#set text(
  lang: "ja",
  font: ("New Computer Modern", "Noto Serif CJK JP", "Hiragino Mincho ProN", "IPAexMincho"),
  size: 10.5pt,
)
#set par(justify: true, leading: 0.8em, first-line-indent: 0pt)
#set heading(numbering: "1.")
#show heading: set text(font: ("Noto Sans CJK JP", "Hiragino Sans", "IPAexGothic"))
#show heading.where(level: 1): it => {
  v(0.8em)
  it
  v(0.3em)
}
#show raw: set text(font: ("DejaVu Sans Mono", "Noto Sans Mono CJK JP"), size: 9pt)
#show raw.where(block: true): block.with(fill: luma(245), inset: 8pt, radius: 3pt, width: 100%)
#show link: set text(fill: rgb("#1a5fb4"))

// Linux → FreeBSD の対応を1行で書くための関数
#let map(linux, bsd, note: none) = [
  - #linux #sym.arrow.r #bsd #if note != none [ — #note]
]

#align(center)[
  #text(size: 20pt, weight: "bold", font: (
    "Noto Sans CJK JP",
    "Hiragino Sans",
  ))[Linuxユーザーのための FreeBSD 入門]
  #v(0.2em)
  #text(size: 10pt, fill: luma(90))[2026年12月12日時点 / 対象: FreeBSD 15.x]
]

#v(1em)
#outline(depth: 1, indent: auto)
#pagebreak()

= FreeBSD と Linux の根本的な違い

FreeBSD は「カーネル+ディストリビューション」ではなく、カーネルとユーザーランドを一つのプロジェクトが一体で開発する完全な OS です。この一点を理解すると、Linux との違いのほとんどが説明できます。

- *ベースシステムとサードパーティの分離*: カーネル、libc、シェル、coreutils 相当のコマンド、設定ファイルは「ベースシステム」として `/` と `/usr` に入ります。後から入れるソフトウェアはすべて `/usr/local` に入り、設定も `/usr/local/etc` に置かれます。Linux のように `/etc` に全部が混ざることはありません。
- *ディストリビューションは一つ*: Debian や Arch のような選択肢はなく、FreeBSD 本体が一つあるだけです(派生 OS として GhostBSD などはあります)。
- *ライセンス*: カーネルとベースは BSD ライセンス(2条項)が中心で、GPL ではありません。そのため GNU ツールとは別実装のコマンドが入っています。
- *ドキュメント文化*: FreeBSD Handbook と man ページが公式の一次資料で、品質が高く最新に保たれています。Arch Wiki に頼る感覚で Handbook を読むのが近道です。
- *得意分野*: ZFS、jails、pf、ネットワークスタック、長期的に安定した設計が強みです。

NixOS に慣れている人は、「宣言的ではないが、設定がごく少数のテキストファイルに集約されていて見通しが良い OS」と捉えると違和感が少ないでしょう。ディレクトリ構成の全体は `man hier` で確認できます。

= バージョンとリリースモデル

2026年12月12日時点で、これから始めるなら 15.1-RELEASE(2026年6月16日リリース、サポートは2027年3月31日まで)を選びます。15.2-RELEASE は2026年12月15日に予定されています。

- *14 系(Legacy)*: 14.4 は2026年12月31日、14.5 は2027年6月30日でサポート終了します。新規導入では選ぶ理由がありません。
- *15 系(Production)*: stable/15 ブランチ全体は2029年12月31日までサポートされます。

ブランチは3種類あり、Linux のどれに近いかで覚えると早いです。

+ *RELEASE*: 普段使う版。Debian stable のような位置づけで、マイナー版ごとにおよそ9〜10か月のサポートがあります。
+ *STABLE*: 次のマイナーリリースに向けて変更が入るブランチ。Debian testing に近い感覚です。
+ *CURRENT*: 開発版(main ブランチ)。Debian unstable や Arch の最先端に相当し、壊れることもあります。

なお 15.0 で i386、armv6、32ビット powerpc が廃止されました。古い32ビット PC には入りません。

= インストールとシステム更新

最初は VM(QEMU/virt-manager、VirtualBox など)に amd64 の ISO を入れて練習するのが安全です。インストーラ `bsdinstall` は対話式で、ルートファイルシステムには ZFS を選ぶのがおすすめです(ブート環境が使えるため)。

ベースシステムの更新方法は現在2通りあり、移行期にあります。

- *freebsd-update(従来方式)*: ベースを「配布セット」として管理し、バイナリ差分で更新します。15 系の間は使えますが、FreeBSD 16.0 で廃止予定です。
- *pkgbase(新方式)*: ベースシステムそのものを `FreeBSD-base` リポジトリのパッケージとして入れ、`pkg` で管理します。15.0 で導入された新しい仕組みで、15.x では選択式です。既存の 14.0 以降のシステムは `pkgbasify` で変換できます。

freebsd-update を使う場合のよく使う流れです。

```sh
# セキュリティパッチの適用
freebsd-update fetch
freebsd-update install

# マイナー/メジャーアップグレード(例)
freebsd-update -r 15.2-RELEASE upgrade
freebsd-update install   # 再起動後にもう一度実行する
```

pkgbase を使う場合は、ベースもアプリも `pkg upgrade` で一緒に更新されます。ただしリリース間のアップグレード手順はリリースごとの案内を必ず確認してください。

Linux との大きな違いは、*カーネルとユーザーランドが常に同じバージョンで揃う*点です。カーネルだけ新しくする、という運用は基本的にしません。

= パッケージ管理: pkg と ports

サードパーティのソフトは、ビルド済みバイナリの `pkg` か、ソースからビルドする ports ツリーで入れます。普段は pkg だけで足ります。

- *pkg*: apt や dnf に相当するバイナリパッケージ管理です。初回は `pkg` を実行するとブートストラップされます。
- *ports*: `/usr/ports` にあるビルドレシピ集で、Gentoo の ebuild や Arch の PKGBUILD に近いものです。ビルドオプションを変えたいときに使います。`git clone https://git.FreeBSD.org/ports.git /usr/ports` で取得します。
- *poudriere*: ports から自前のパッケージリポジトリを作るツールです。オプションを変えたパッケージを複数台に配るなら、ports を直接 make するより poudriere を使います。
- *quarterly と latest*: 公式リポジトリには、四半期ごとに固定される `quarterly`(既定)と、常に最新の `latest` があります。新しい版が欲しければ `/usr/local/etc/pkg/repos/FreeBSD.conf` で `latest` に切り替えます。

apt との対応です(左が Debian、右が FreeBSD)。

#map(`apt update`, `pkg update`)
#map(`apt install foo`, `pkg install foo`)
#map(`apt upgrade`, `pkg upgrade`)
#map(`apt remove foo`, `pkg delete foo`)
#map(`apt autoremove`, `pkg autoremove`)
#map(`apt search foo`, `pkg search foo`)
#map(`apt show foo`, `pkg info foo`, note: [未インストールなら `pkg rquery`])
#map(`dpkg -L foo`, `pkg info -l foo`)
#map(`dpkg -S /path`, `pkg which /path`)
#map(`debsecan`, `pkg audit -F`, note: [インストール済みパッケージの脆弱性確認])

Nix と違い、pkg は同じパッケージの複数バージョンを並べて入れたり、世代単位でロールバックしたりする仕組みを持ちません。ロールバックは後述の ZFS ブート環境で実現するのが FreeBSD 流です。

= 設定ファイルとサービス管理

FreeBSD に systemd はありません。init は BSD 式の rc スクリプトで、システム設定の大半は `/etc/rc.conf` 一つに `変数名="値"` の形で書きます。

```sh
# /etc/rc.conf の例
hostname="hexe.rei78.cc"
ifconfig_em0="DHCP"
sshd_enable="YES"
zfs_enable="YES"
```

`/etc/rc.conf` は手で編集してもよいですが、`sysrc` を使うと書き間違いを防げます。

```sh
sysrc sshd_enable=YES      # 有効化(rc.conf に追記)
sysrc -a                   # 現在の設定を一覧
service sshd start         # 起動
service sshd enable        # sysrc と同じく有効化
service -e                 # 有効なサービスの一覧
```

systemd との対応です。

#map(`systemctl enable --now nginx`, `service nginx enable && service nginx start`)
#map(`systemctl status nginx`, `service nginx status`)
#map(`systemctl list-units`, `service -e`)
#map(`/etc/systemd/system/*.service`, [`/etc/rc.d/` と `/usr/local/etc/rc.d/` のシェルスクリプト])
#map(`journalctl`, [`/var/log/messages` などのテキストログ], note: [ローテーションは `newsyslog`])
#map([systemd timer], [`cron` と `periodic`], note: [`periodic` は日次・週次・月次の保守])

ほかに覚えておく設定ファイルは次の通りです。

- `/boot/loader.conf`: 起動時に読み込むカーネルモジュールとチューニング値。GRUB の設定とカーネルコマンドラインに相当します。
- `/etc/sysctl.conf`: 実行時のカーネルパラメータ。考え方は Linux と同じですが、名前は `kern.` や `net.inet.` などで異なります。
- `/usr/local/etc/`: pkg で入れたソフトの設定はすべてここです。nginx なら `/usr/local/etc/nginx/nginx.conf` です。
- `/etc/defaults/rc.conf`: 全変数の既定値の一覧。直接は編集せず、読むためのファイルです。

= コマンドの違い(BSD ユーザーランド)

同じ名前のコマンドでも、GNU 版ではなく BSD 版なのでオプションが少し違います。シェルスクリプトを書くときに一番つまずく部分です。

- `sed -i`: BSD 版は拡張子引数が必須です。`sed -i '' 's/a/b/' file` と空文字を渡します。
- `ls --color`: 使えません。`ls -G` で色が付きます。
- `grep -r`: 15.0 からシンボリックリンクを辿らなくなりました。辿るなら `grep -R` です。
- `ps aux`: そのまま使えます。`ps -ef` 形式は使えません。
- `top`: BSD 版です。`htop` や `btop` は pkg で入ります。

Linux のコマンドとの対応です。

#map(`ss -tlnp`, `sockstat -4l`, note: [待ち受けポートとプロセス])
#map(`ip addr`, `ifconfig`)
#map(`ip route`, `netstat -rn`)
#map(`free -h`, [`top` の表示や `sysctl hw.physmem`])
#map(`lsblk`, [`geom disk list` と `gpart show`])
#map([`lspci` / `lsusb`], [`pciconf -lv` と `usbconfig`])
#map([`modprobe` / `lsmod`], [`kldload` / `kldstat`])
#map(`useradd`, [`adduser`(対話式)か `pw useradd`])
#map(`sudo`, [`doas` か `sudo` を pkg で導入], note: [ベースの `su` は wheel グループのみ])

起動時のログは `/var/run/dmesg.boot` に残ります。

ログインシェルの既定は `sh` です。bash は `/usr/local/bin/bash` に入るので、`#!/bin/bash` は動きません。スクリプトは `#!/bin/sh` で POSIX sh として書くか、`#!/usr/bin/env bash` にします。Nushell も `pkg install nushell` で使えます。

GNU 版に慣れていて困るなら、`pkg install coreutils gsed gnugrep` で `gls` や `gsed` のような g 接頭辞付きの GNU 版を入れられます。ただし BSD 版に慣れる方が長期的には楽です。

= ファイルシステム: ZFS とブート環境

FreeBSD では ZFS(OpenZFS)がカーネルに標準で組み込まれ、ルートファイルシステムとして公式にサポートされます。Linux のように DKMS やライセンス問題を気にする必要はありません。もう一つの選択肢は軽量な UFS で、メモリが少ない機器や小さな VM で使います。

```sh
zpool status                          # プールの状態
zfs list                              # データセット一覧
zfs create zroot/home/rei/projects    # データセット作成
zfs snapshot zroot/home/rei@before    # スナップショット
zfs rollback zroot/home/rei@before    # 巻き戻し
zfs send ... | ssh host zfs recv ...  # 別マシンへの複製
```

*ブート環境(Boot Environment)* は FreeBSD を使う一番の利点です。ルートの ZFS データセットをクローンしておき、更新に失敗したらブートメニューから古い環境を選んで起動できます。NixOS の世代に似た安心感を、ファイルシステム層で実現しています。

```sh
bectl create before-15.2    # 現在の状態を保存
bectl list                  # 一覧
bectl activate before-15.2  # 次回起動でこの環境を使う
```

大きな更新の前に `bectl create` する習慣を付けると、失敗を恐れずに試せます。

= ネットワークとファイアウォール

ネットワークインターフェース名はドライバ名+番号です。Intel の有線なら `em0` や `igb0`、Realtek なら `re0`、VM の virtio なら `vtnet0` です。`ifconfig` で確認します。

```sh
# /etc/rc.conf
ifconfig_em0="DHCP"
# 固定 IP の場合
ifconfig_em0="inet 192.168.1.10/24"
defaultrouter="192.168.1.1"
```

無線 LAN は、物理デバイス(例: `iwlwifi0`)の上に `wlan0` という仮想インターフェースを作って使います。接続設定は `/etc/wpa_supplicant.conf` に書きます。

```sh
sysrc wlans_iwlwifi0="wlan0"
sysrc ifconfig_wlan0="WPA DHCP"
```

ファイアウォールは pf と ipfw の2つがベースに入っています。OpenBSD 由来の pf が読みやすく、入門にはこちらを勧めます。iptables / nftables の代わりと考えてください。

```sh
# /etc/pf.conf の最小例
ext_if = "em0"
set skip on lo
block in all
pass out all keep state
pass in on $ext_if proto tcp to port { 22 80 443 }
```

```sh
sysrc pf_enable=YES
service pf start
pfctl -nf /etc/pf.conf   # 構文チェック
pfctl -f /etc/pf.conf    # 再読み込み
pfctl -s rules           # 現在のルール表示
```

SSH 越しに作業するときは、自分の接続を遮断しないよう、必ず先に 22 番を許可する行を入れてから有効化します。

= jails と bhyve

*jails* は2000年から存在する OS レベルのコンテナです。Docker のようなイメージ配布の文化は薄く、「ベースシステムをもう一つ丸ごと置いて隔離する」軽量な仕組みです。ZFS のデータセットと組み合わせると、作成も破棄も一瞬です。

- 定義は `/etc/jail.conf`(または `/etc/jail.conf.d/`)に書きます。
- 一覧は `jls`、中でコマンドを実行するには `jexec <名前> sh` を使います。
- 手で管理するのが面倒なら、管理ツールの Bastille や AppJail を使います。docker-compose に近い使い勝手を得られます。
- 自宅サーバで Web サーバ、DB、DNS などをサービスごとに jail に分けるのが典型的な使い方です。

*bhyve* はベースに入っている型1寄りのハイパーバイザで、KVM に相当します。Linux や Windows のゲストを動かせます。素の `bhyve` コマンドは引数が多いので、`vm-bhyve` パッケージで管理するのが一般的です。

= Linux 互換レイヤとデスクトップ利用

*Linuxulator* は Linux のバイナリをそのまま実行する互換レイヤです。WSL1 に似た仕組みで、エミュレーションではなくシステムコール変換です。

```sh
sysrc linux_enable=YES
service linux start
pkg install linux_base-rl9   # Rocky Linux 9 ベースのユーザーランド
```

ソース非公開の Linux 専用ツールを動かすときに便利ですが、すべてが動くわけではありません。

デスクトップとしても使えますが、Linux より手作業が多くなります。

- GPU ドライバは Linux の DRM ドライバを移植した `drm-kmod` パッケージで入れます。Intel なら `sysrc kld_list+=i915kms`、AMD なら `amdgpu` を読み込みます。
- KDE Plasma 6 や GNOME、Xfce は pkg で入ります。Wayland(sway など)も使えますが、Xorg の方が情報が多く安定しています。
- ノートPCは機種差が大きいです。ThinkPad は比較的相性が良い部類ですが、無線 LAN、スリープ、指紋認証などは事前に情報を調べてください。
- 最初の一台は、サーバ用途(VM か余った PC)から始める方が挫折しにくいです。

= 学習ロードマップと参考資料

次の順番で進めると、Linux の知識を活かしながら FreeBSD らしい部分に早く到達できます。

+ VM に 15.1 を ZFS でインストールし、`man hier` でディレクトリ構成を眺める。
+ `pkg` で普段のツール(エディタ、シェル)を入れ、`sysrc` と `service` で sshd を有効にする。
+ `bectl create` を取ってから、`freebsd-update` でパッチを当てる。
+ pf で最小限のファイアウォールを組む。
+ jail を一つ作り、その中で nginx を動かす。
+ ports か poudriere でパッケージを1つ自分でビルドしてみる。

参考資料です。

- #link("https://docs.freebsd.org/en/books/handbook/")[FreeBSD Handbook] — 公式の総合マニュアル。最初に頼るべき一次資料です。
- #link("https://www.freebsd.org/releases/")[リリース情報] — 現行版とサポート期限の一覧。
- #link("https://www.freebsd.org/releases/15.1R/relnotes/")[FreeBSD 15.1 リリースノート] — アップグレード手順と pkgbase の注意点。
- #link("https://www.freebsd.org/releases/15.0R/relnotes/")[FreeBSD 15.0 リリースノート] — pkgbase 導入と既定値の変更点。
- #link("https://www.freebsd.org/releases/15.2R/schedule/")[FreeBSD 15.2 リリース予定] — 次期版のスケジュール。
- #link("https://forums.freebsd.org/")[FreeBSD Forums] — 公式フォーラム。
- man ページ: `rc.conf(5)`、`pkg(8)`、`bectl(8)`、`pf.conf(5)`、`jail(8)`、`tuning(7)` を最初に読むと全体像がつかめます。
