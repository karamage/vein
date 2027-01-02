<div align="center">
  <img src="assets/icon.png" alt="Vein のロゴ" width="120" height="120">

  <h1>Vein</h1>

  <h3>Blood コンパイラが見ている世界を、あなたにも。</h3>
  <p>AI コーディングエージェントを内蔵した <a href="https://blood-lang.org">Blood</a> 向けのネイティブ macOS エディタです。Vein 自身も Blood で書かれています。借用や移動を通じた値の流れを追い、副作用を関数呼び出し単位で辿り、AI の編集による意味の変化を受け入れる前に確認できます。</p>

  <p>
    <a href="https://github.com/karamage/vein/releases/latest/download/Vein.dmg"><strong>macOS 版をダウンロード</strong></a> ·
    <a href="https://karamage.github.io/vein/ja/#features">3 つの機能を見る</a> ·
    <a href="https://karamage.github.io/vein/ja/#agent">エージェントのデモを試す</a> ·
    <a href="README.md">English</a>
  </p>
  <p>
    <img src="https://img.shields.io/badge/macOS-15%2B_(Apple_silicon)-000000?logo=apple&logoColor=white" alt="macOS 15 以降 Apple silicon">
    <img src="https://img.shields.io/badge/Written_in-Blood-C83232" alt="Blood 製">
    <img src="https://img.shields.io/badge/App_Size-3.0_MB-2ea44f" alt="アプリサイズ 3.0 MB">
    <img src="https://img.shields.io/badge/Claude_Code_%2F_API-optional-555555" alt="Claude Code / API は任意">
    <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-yellow.svg" alt="MIT License"></a>
  </p>

  <p><a href="https://karamage.github.io/vein/ja/">公式サイト</a> · <a href="https://github.com/karamage/vein/releases/latest">リリース一覧</a></p>

  <p>⭐ <strong>Blood コードの読み書きや AI レビューに役立ったら、スターを付けてもらえると他の開発者にも届きやすくなります。</strong><br>
  新機能やプロダクトの最新情報は X の <a href="https://x.com/kara_mage">@kara_mage</a> で案内しています。</p>
</div>

<p align="center">
  <a href="https://karamage.github.io/vein/ja/">
    <img src="docs/social.jpg" alt="Vein — Blood コンパイラが見ている世界を、あなたにも。Ownership Vision・Effect Map・Semantic Diff。" width="960">
  </a>
</p>

> [!NOTE]
> このプロジェクトは独立したオープンソースプロジェクトであり、Anthropic とは関係がなく、Anthropic の承認や支援も受けていません。Claude は Anthropic, PBC の商標です。

## 🌟 概要

[Blood](https://blood-lang.org) は所有権システムと明示的なエフェクトシステム（サービスを表す `needs` と型付きエラーを表す `fails`）を備えた静的型付けシステム言語です。一般的なエディタでは、こうしたコンパイラの解析結果はエラーが出たときにしか見えません。さらに AI エージェントにコードを書かせたとき、テストが通っただけでは「ファイルアクセスが密かに増えていないか」「新しいエラーや `.clone()` が混ざっていないか」「公開 API が変わっていないか」を素早く見抜くのは困難です。

**Vein** は、Blood コンパイラが把握している情報をそのまま **約 3.0 MB のネイティブ macOS エディタ**（Electron も Web ビューも不使用）へ統合します。

| 機能 | 見えること |
| --- | --- |
| [**Ownership Vision**](#1-ownership-vision) | 値の流れが見える。値がどこで所有・借用・複製・移動され、いつ借用が終わるか |
| [**Effect Map**](#2-effect-map) | 副作用の流れが見える。どの呼び出しがファイルアクセスなどを必要とし、どこでエラーが処理されるか |
| [**Semantic Diff**](#3-semantic-diff) | AI が変えた意味が見える。AI の編集でどの `needs`・`fails`・公開 API・`.clone()`・FFI が変わったか |
| [**コンパイラ検証付き AI エージェント（`⌘L` / `⌘K`）**](#4-ai-コーディングエージェントとインライン編集) | 編集後に `blood check` と `blood test` を自動実行し、Keep / Undo を選ぶまで差分を保持 |

## 🆚 ほかの方法との違い

| | Vein | 汎用エディタ（VS Code / Cursor 等） | CLI コーディングエージェント単体 |
| --- | --- | --- | --- |
| 所有権と借用の把握 | **Ownership Vision** がコンパイラ解析から所有・借用・複製・移動のレールを常時可視化 | コンパイルエラーが出て初めて気づく | コードを読みながらのインライン可視化なし |
| 副作用とエラーの追跡 | **Effect Map** が `needs` / `provide` / `fails` / ハンドラを呼び出し先・呼び出し元へ双方向に追跡 | ファイル横断検索で呼び出し経路を手作業で追う | エージェントに都度聞くか手作業で読む必要がある |
| AI 編集のレビュー | **Semantic Diff** がサービス・エラー・公開 API・`.clone()`・FFI の変化を *Keep / Undo* の上に要約 | 行単位のテキスト差分のみで、意味的な影響を見落としやすい | ターミナル差分のみでハンク単位の対話レビューができない |
| コンパイラによる自動検証 | AI 編集後に `blood check` と `blood test` を自動実行し、失敗時は最大 3 回まで自動修正 | 手動実行や都度のプロンプト指示が必要 | エージェントの指示遵守や手動チェックに依存 |
| 軽さと応答速度 | **3.0 MB** のネイティブ Blood アプリ。起動 0.27 秒、20,000 行で 0.3 ms/打鍵、待機 CPU 0.1% | Electron / Chromium により数百 MB〜数 GB のメモリを消費 | 軽量だがエディタ・アウトライン・ホバー等がない |

<sub>右 2 列は一般的な構成です。環境や設定によって異なります。</sub>

## 📋 目次

- [🌟 概要](#-概要)
- [🆚 ほかの方法との違い](#-ほかの方法との違い)
- [✨ 機能](#-機能)
  - [1. Ownership Vision](#1-ownership-vision)
  - [2. Effect Map](#2-effect-map)
  - [3. Semantic Diff](#3-semantic-diff)
  - [4. AI コーディングエージェントとインライン編集](#4-ai-コーディングエージェントとインライン編集)
  - [5. オフライン Tab 補完と Blood 言語サポート](#5-オフライン-tab-補完と-blood-言語サポート)
  - [6. Vim モード・設定・エディタ機能](#6-vim-モード設定エディタ機能)
- [⚡ 小さく、速く、軽い](#-小さく速く軽い)
- [🚀 macOS にインストール](#-macos-にインストール)
  - [ソースからビルドする](#ソースからビルドする)
- [📖 使い方](#-使い方)
  - [同梱サンプルで 3 つの機能を試す](#同梱サンプルで-3-つの機能を試す)
  - [主なキーボードショートカット](#主なキーボードショートカット)
  - [設定ファイルと環境変数](#設定ファイルと環境変数)
  - [CLI・ヘッドレス実行](#cliヘッドレス実行)
- [AIの設定](#aiの設定)
- [🏗 仕組み](#-仕組み)
- [🔒 セキュリティとプライバシー](#-セキュリティとプライバシー)
- [🚧 制限事項](#-制限事項)
- [🛠 Vein の開発](#-vein-の開発)
- [🤝 コントリビュート](#-コントリビュート)
- [📄 ライセンス](#-ライセンス)
- [🙏 謝辞](#-謝辞)

## ✨ 機能

<a id="ownership-vision"></a>
### 1. Ownership Vision

**`names` を次に変更できるのはどこからか。** [voyage.blood](tests/sample/src/voyage.blood#L10-L17) では、11 行目で `first` が `names` を借用します。青い線はその借用が最後に使われる 12 行目の `first.len()` で終わります。その行のあとから `names` を変更できます。

- **コンパイラ解析にもとづく値の追跡**: ローカル変数、引数、または `let` 行にカーソルを置くと、所有（`● owned`）、借用（`├ lent to`）、最終使用箇所（`└ last use`）、複製（`◆ cloned`）、移動（`→ moved`）を行横のラベルとレールで表示します。
- **借用側からの逆引き**: 借用している変数や引数を選ぶと、所有元と借用が終わる位置が分かります。
- **所有権エラーとの連動**: コンパイラが所有権エラーを報告したときは、移動や借用の原因となった行と結びつけて表示します。
- **ワンキーで切り替え**: **⌥⌘O**（または設定画面の *Ownership Vision*）でいつでも表示を切り替えられます。

<p align="center">
  <img src="docs/ownership-vision.webp" alt="Ownership Vision が names の宣言から 2 つの借用と複製を経て Crew への移動までを辿っている様子" width="880">
  <br>
  <sub>Ownership Vision — <code>voyage.blood</code> で <code>names</code> の宣言から 2 つの借用・複製を経て <code>Crew</code> へ移動するまでの流れを可視化</sub>
</p>

<a id="effect-map"></a>
### 2. Effect Map

**なぜ `note` にファイルアクセスが必要なのか。** [logbook.blood](tests/sample/src/logbook.blood#L15-L18) を開き、`note` の上の *Effect Map* をクリックするか **⌥⌘E** を押して `Fs` を選びます。`note → read_log → Fs.read` と辿ると、実際にファイルを読んでいる行に到達します。**Tab** を押すと向きが反転し、呼び出し元を遡って `MemFs` を供給しているテストまで辿れます。

- **サービスとエラーを一覧表示**: 関数が `needs` / `provides` するサービスと、`fails` / `handles` するエラーを 1 つのパネルに整理します。
- **双方向の呼び出し追跡**: *Why it is needed*（呼び出し先へ下って具体的なサービス操作や `fail` 文へ到達）と *Who it reaches*（呼び出し元へ遡って `provide` レイヤーやエラー処理箇所を確認）を切り替えられます。
- **キーボード完結の操作**: 矢印キーでツリーを辿り、**⏎** で該当行へ移動、**⌥↑** / **⌥↓** でサービスやエラーを切り替え、**Tab** で方向を反転できます。任意の行で **⌥⌘E** を押すと、その関数を起点に開き直せます。

<p align="center">
  <img src="docs/effect-map.webp" alt="Effect Map が note から Fs.read および Fs.write_atomic への呼び出しを辿っている様子" width="880">
  <br>
  <sub>Effect Map — <code>logbook.blood</code> の <code>note</code> から <code>Fs.read</code>・<code>Fs.write_atomic</code> への経路を辿り、Tab で <code>MemFs</code> を供給する呼び出し元へ遡る</sub>
</p>

<a id="semantic-diff"></a>
### 3. Semantic Diff

**テストは通った。AI は何を変えたのか。** 下の例では、エージェントがログを読む関数を 2 つ追加しています。どちらも `Fs` を必要としますが、`IoError` で失敗しうるのは `first` だけです。Semantic Diff は *Keep* と *Undo* の上にその違いを表示します。

- **テキスト差分を超える意味の要約**: エージェント（**⌘L**）やインライン編集（**⌘K**）の前後で Blood ソースを比較します。タブで開いていない変更ファイルも対象です。
- **6 つの意味的シグナルを検出**: `needs` サービス、`fails` エラー、公開関数のシグネチャ、型への `@sealed` の付け外し、変更ハンク内の明示的な `.clone()` 呼び出し、`extern service` および `@export` の名前付き FFI シンボルの増減・変更を検出します。
- **該当行へのジャンプとリアルタイム更新**: 件数を展開して関数を選び、変更項目をクリックすると該当行へ移動できます（削除された行も確認できます）。ハンクごとに Keep / Undo するたびにサマリーも即時更新されます。

<p align="center">
  <img src="docs/semantic-diff.webp" alt="Semantic Diff が Fs を必要とする 2 つの関数と IoError で失敗しうる 1 つの関数を、3 件の成功したテストとともに表示している様子" width="880">
  <br>
  <sub>Semantic Diff — 3 件のテスト成功と並べて、<code>Fs</code> を必要とする 2 関数と <code>IoError</code> で失敗しうる 1 関数の違いを Keep / Undo の上に明示</sub>
</p>

### 4. AI コーディングエージェントとインライン編集

- **内蔵 AI コーディングエージェント（`⌘L`）**: **Claude Code** または **Claude API** を使い、プロジェクトの編集モードと読み取り専用の質問モードを切り替えて利用できます。選択範囲のチャット追加（**⇧⌘A**）、*Fix Problem with AI*（**⇧⌘.**）、*Explain Selection*、*Write Tests for Selection*、*Write Commit Message with AI* などの専用コマンドも備えています。
- **コンパイラとテストによる自動検証ループ**: エージェントの編集が終わると、Vein が自動で `blood check` と `blood test` を実行します。失敗したときはエラー内容や失敗テストの詳細をエージェントへ返し、最大 **3 回** まで修正をやり直します。
- **インライン差分レビューと完全復元**: エージェント実行前にプロジェクトのファイル状態をスナップショット保持します。変更箇所にはハンク単位の *Keep* / *Undo* バーが付き、**⌘⏎** で一括採用、**⌘⌫** で一括破棄、または *Restore Files from Before the Last Agent Run* で実行前の状態へ戻せます。
- **インライン編集（`⌘K`）**: 選択行の書き換えやカーソル位置へのコード生成を依頼すると、生成中の差分がその場に表示され、完了後に Semantic Diff を確認してから採用できます。

<p align="center">
  <img src="docs/vein.png" alt="AI コーディングエージェントが Vec2.unit を追加し、コンパイラエラーを自動修正して 3 件のテストを通過し、Keep / Undo の確認を待っている画面" width="880">
  <br>
  <sub>コンパイラ検証付きエージェント — <code>Vec2.unit</code> の追加で起きたコンパイルエラーを自動修正し、3 件のテスト成功後に Keep / Undo で確認できる</sub>
</p>

### 5. オフライン Tab 補完と Blood 言語サポート

- **オフラインで即座に動く Tab 補完**: ネットワークを使わずにグレーの候補を提示し、**Tab** で確定できます。`match` の足りない分岐、構造体リテラルの足りないフィールド、直前の編集・リネームを次に適用すべき箇所をローカルで補完します。設定で *AI suggestions* を有効にすると、モデルによる補完候補も重ねられます。
- **Blood-aware Tab**: Blood のコードとして次に必要になる記述も Tab で補えます。書き方が複数ある場合は行の横に候補が並びます。**⇧Tab** で次の候補に切り替え、クリックで選択、**Esc** で閉じます。

  | 編集中の状況 | Tab で補えるコード |
  | :--- | :--- |
  | `fails` を持つ関数を呼んだ | `?`、`??` による既定値、呼び出しを囲む `try … catch` |
  | `catch` を書いている | まだ処理していないエラーやバリアントの分岐 |
  | 関数が宣言していないサービスを使った | 関数の `needs` への追加（`?` で伝播したエラーは `fails` に追加） |
  | `linear` 型の値を取得した | 解放する関数を特定できる場合に、その `defer` |
  | trait の `impl` を書き始めた | 未実装のメソッドの雛形 |
  | 借用した値を所有するフィールドに入れた | 型に応じた `.to_owned()`、`.to_vec()`、`.clone()` |
  | `@derive(` を書いた | その型で使える derive（補完リストに表示） |
  | 型の上に `@` を書いた | その宣言に付けられる `derive` と `sealed`（補完リストに表示） |
- **Derive Peek（`⌥⌘P`）**: `@derive` をクリックすると、コンパイラが生成したコードを型定義の直下で読めます。必要な実装だけを開いたりコピーしたりでき、閉じると元の位置に戻ります。未保存の編集があるときは、保存済みのファイルに対する結果であることを表示します。
- **Clone Lens（`⌥⌘C`）**: 値を複製する箇所と借用で済んでいる箇所をコードの横に表示します。`◆ explicit copy` は明示的な複製、`◆ may copy` は `Vec.get` のように要素があれば複製する呼び出し、`○ borrows` は借用、`◇ plain copy` は数値などメモリを持たない値の複製です。*Copies* パネルにはループ内の複製が並び、複製をなくしてもコンパイラが受け入れる箇所は、ワンクリックで複製を外すか借用に置き換えられます。初期設定ではオフです。
- **Failure Replay（`⌥⌘R` / `⌥⌘T`）**: `(seed: u64, mut t: std.Tape)` を受け取るテストの上にある *Fuzz* をクリックすると、テストが失敗する入力を探します。見つかった入力はコンパイラが縮小したうえで *Tests* パネルに残り、再起動後も使えます。
  - *Replay* は、まったく同じ入力でテストを再実行します。修正後には、その入力で成功するようになったかを表示します。テスト全体の合格とは区別して示します。
  - *Trace* は、失敗したときの実行を行単位で追います。実行された行と値がパネルに並び、値はコードの横にも表示されます。入力を取らないテストの失敗にも使えます。
  - *Keep as Test* は、入力を固定したテストを元のテストの下に追加します。*Fix with AI* は、失敗の理由、入力、再実行コマンド、追跡した行をまとめてエージェントに渡します。
- **Test Playground（`⌥⌘G`）**: 関数の上にある *Try* をクリックすると、本物ではないサービスを使ってその関数を呼び出せます。Vein が関数の `needs` を読み、`MemFs`、`Clock.Fixed`、`Env.Test`、`Log.Sim` などのテスト用 layer と、プロジェクト内の layer から使えるものを並べます。
  - 引数、仮想ファイル、環境変数を入力して試します。ファイルや変数のチェックを外すと、それが欠けている場合の動作を確認できます。
  - *Run* は、返り値または失敗の内容、出力、ログ、呼び出し後の `mut` 引数、変化したファイルを表示します。ファイルやログの横の *Expect This* を押すと、その内容が確認項目になります。実行にはプロジェクトの一時的な写しを使い、未保存の編集も反映します。
  - *Should Hold* には、実行結果をもとにした確認項目が提案されます。書き換えや追加もでき、`result == 1` や `fails std.sys.IoError { kind: .NotFound, .. }` のように書きます。*Save as Test* は、`provide` 付きのテストを関数の下に追加します。
- **充実した Blood 言語サポート**:
  - コンパイラのシンボルマップ（`blood map`）にもとづく、ドットの前の型を踏まえた補完
  - 関数呼び出し入力中のシグネチャ表示、ホバーでの型とドキュメント表示（**⌃K**）
  - 行横へのインラインエラー表示（**F8** / **⇧F8** で問題間を移動）
  - 定義へ移動（**F12**）、呼び出し元の検索（**⇧F12**）、ジャンプ履歴（**⌃-** / **⌃⇧-**）、プロジェクト全体のリネーム（**F2**）、アウトライン表示、コード内の実行・テストボタン（**⌘R**, **⌘U**, **⌥⌘U**）

### 6. Vim モード・設定・エディタ機能

- **本格的な Vim モード**: 設定画面または **⇧⌘P** の *Toggle Vim Mode* で有効化できます。Normal / Insert / Visual / Visual Line モード、各種モーション、オペレータ（`d`, `c`, `y`, `<`, `>`, `gu`, `gU`, `g~`, `gc`）、テキストオブジェクト（`iw`/`aw`、引用符、括弧、段落）、回数指定、レジスタ（`"+` はクリップボード）、`.` リピート、`/`・`?` 検索、折りたたみ（`za`/`zo`/`zc`/`zM`/`zR`）、ジャンプ履歴（`⌃O`/`⌃I`）、よく使う `:` コマンドを Vein の `⌘` ショートカットと併用できます。コマンド入力は IME を通さず処理されるため、日本語入力がオンのままでも操作できます。
- **1 画面で完結する設定（`⌘,`）**: テーマ（Dark / Light）、文字サイズ、フォント（等幅 `.ttf/.ttc` パスまたはフォントファミリー名、空でシステム標準）、折り返し、Vim モード、Ownership Vision、Clone Lens、AI バックエンドとモデル、エージェント自動検証、AI 補完を 1 画面で変更できます。変更は即時反映され、`~/.config/vein/settings.json` に保存されます（*Open Settings File* で直接開けます）。
- **日常の開発に必要なネイティブ機能**: サイドバーの右クリックによるファイル操作（新規ファイル・フォルダ、名前の変更、ゴミ箱への移動、パスのコピー、Finder で表示）、ファイルパレット（**⌘P**）、コマンドパレット（**⇧⌘P**）、ファイル内・プロジェクト内シンボル検索（**⇧⌘O** / **⌘T**）、マルチカーソル（**⌥⌘↑/↓**, **⌘D**, **⇧⌘L**）、コード折りたたみ（**⌥⌘[** / **⌥⌘]**）、プロジェクト横断の検索・置換（**⇧⌘F**）、Git の変更一覧・前回コミットとの比較・ステージ・コミット（**⌃⇧G**）、内蔵 PTY ターミナル（**⌃`**）。

## ⚡ 小さく、速く、軽い

アプリ全体は **3.0 MB** で、Electron も Web ビューも使っていません。

| 項目 | 実測値 |
| --- | --- |
| **アプリサイズ** | 3.0 MB（ZIP 圧縮時は 1.6 MB） |
| **入力応答** | 20,000 行のファイルで 1 打鍵のレイアウトと描画に 0.3 ms |
| **スクロール** | 同じ 20,000 行のファイルで 1 フレームあたり 0.03 ms |
| **起動時間** | 起動から最初のフレーム描画まで 0.27 秒 |
| **待機時** | CPU 使用率 0.1%。変化がなければ描画しません |
| **メモリ** | Vein 自身のソースを開いた状態で 95 MB（うち約 58 MB はウィンドウの Retina バッファ） |

Apple M1、macOS 26、1440 × 900 のウィンドウで計測した値です。入力とスクロールの時間は GPU 描画前の Vein 自身の処理時間です。`scripts/bench.sh` を実行すると、お使いの Mac で同じ計測を再現できます。

Blood コンパイラの言語サーバー（`blood lsp`）は別プロセスとして動作し、Vein のソースを開いた状態で約 340 MB のメモリを独自に使用します。

## 🚀 macOS にインストール

### リリース版のダウンロード（推奨）

**[macOS 版 Vein（`Vein.dmg`）をダウンロード](https://github.com/karamage/vein/releases/latest/download/Vein.dmg)**し、ディスクイメージを開いて **Vein** を **Applications** フォルダへドラッグしてください。リリースビルドは Developer ID で署名され、Apple の公証を取得しているため、Gatekeeper の警告なしで起動できます。

### 必要なもの

- **macOS 15 以降**（Apple silicon 搭載 Mac）
- **[`blood` コンパイラ](https://blood-lang.org)**（`0.0.30` で検証済み） — `PATH` や `~/.blood/bin`、`~/.local/bin`、`/opt/homebrew/bin`、`.toolchain/blood` から自動検出します。別のパスを指定したい場合は環境変数 `VEIN_BLOOD` を設定してください。
- **[Claude Code](https://claude.com/claude-code)**（`claude`）または **`ANTHROPIC_API_KEY`** — *任意*（AI エージェント、`⌘K`、AI コマンド、*AI suggestions* を使う場合のみ必要）

### ソースからビルドする

```sh
git clone https://github.com/karamage/vein.git
cd vein
scripts/app.sh          # build/Vein.app をビルド（--opt z --lto thin でサイズ最適化）
open build/Vein.app     # または直接起動: build/vein path/to/project
```

- Vein のビルドに使うコンパイラは `package.blood` で `0.0.30` に固定しています。
- 開発中に高速なデバッグビルドを行いたい場合は `scripts/app.sh --dev` を使えます。
- ローカルでビルドした `.app` は、ビルド時に使ったコンパイラの場所（`VEIN_BLOOD`）を `Info.plist` に記憶するため、Dock や Finder から起動してもそのまま動作します。
- パスを指定せずに起動すると、前回開いていたプロジェクトを自動で開きます。

> [!IMPORTANT]
> 手元でビルドした `.app` はアドホック署名です。初回起動時に macOS がブロックする場合は「システム設定 → プライバシーとセキュリティ → このまま開く」で許可するか、ターミナルから `build/vein path/to/project` を直接実行してください。

## 📖 使い方

```
Blood プロジェクトを開く → Ownership Vision (⌥⌘O) と Effect Map (⌥⌘E) で読む → AI に依頼 (⌘L / ⌘K) → Semantic Diff で確認 → Keep / Undo
```

### 同梱サンプルで 3 つの機能を試す

リポジトリ内のサンプルプロジェクト（`tests/sample` / **Orbit**）を使うと、3 つのコンパイラ連携機能をすぐに体験できます。

```sh
build/vein tests/sample
# または Vein 起動後に ⌘O から tests/sample フォルダを開く
```

1. **Ownership Vision を試す**: [tests/sample/src/voyage.blood](tests/sample/src/voyage.blood#L10-L17) を開き、10 行目の `names` にカーソルを置きます。`● owned` から `├ lent to 'first'`、`◆ cloned`、`→ moved` までのライフサイクルが視覚化されます。
2. **Effect Map を試す**: [tests/sample/src/logbook.blood](tests/sample/src/logbook.blood#L15-L18) を開き、`note` の上の *Effect Map* をクリック（または **⌥⌘E**）して `Fs` を選びます。`Fs.read` や `Fs.write_atomic` への経路を辿ったあと、**Tab** で `MemFs` を供給するテストまで遡れます。
3. **検証付き AI エージェントと Semantic Diff を試す**: [tests/sample/src/vec2.blood](tests/sample/src/vec2.blood) を開き、**⌘L** から「Vec2 に unit メソッドを追加して」と依頼します。`blood check` と `blood test` の自動検証、Semantic Diff による公開 API 変更の要約、**⌘⏎**（Keep）/ **⌘⌫**（Undo）の一連の流れを確認できます。

> [!TIP]
> **⇧⌘P** を押すと、すべてのコマンドと対応するキーボードショートカットを一覧から検索できます。

### 主なキーボードショートカット

| 操作 | ショートカット | 操作 | ショートカット |
| --- | --- | --- | --- |
| コマンドパレット | **⇧⌘P** | ファイルを開く | **⌘P** |
| Ownership Vision 切り替え | **⌥⌘O** | Effect Map を表示 | **⌥⌘E** |
| Derive Peek 切り替え | **⌥⌘P** | Clone Lens 切り替え | **⌥⌘C** |
| AI エージェント開閉 | **⌘L** | インライン AI 編集 | **⌘K** |
| 候補を確定 | **Tab** | 次の候補 | **⇧Tab** |
| AI 変更をすべて Keep | **⌘⏎** | AI 変更をすべて Undo | **⌘⌫** |
| 問題を AI で修正 | **⇧⌘.** | 選択範囲をチャットへ追加 | **⇧⌘A** |
| プログラムを実行 | **⌘R** | プロジェクトを検査 | **⇧⌘C** |
| 全テストを実行 | **⌘U** | カーソル位置のテストを実行 | **⌥⌘U** |
| 失敗した入力で再実行 | **⌥⌘R** | 失敗を行単位で追跡 | **⌥⌘T** |
| 関数を Playground で試す | **⌥⌘G** | | |
| 定義へ移動 / 呼び出し元検索 | **F12** / **⇧F12** | 型とドキュメントを表示 | **⌃K** |
| シンボルをリネーム | **F2** | 次 / 前の問題へ移動 | **F8** / **⇧F8** |
| プロジェクト内検索 | **⇧⌘F** | Git の変更を表示 | **⌃⇧G** |
| サイドバー / パネル開閉 | **⌘B** / **⌘J** | ターミナル開閉 | **⌃`** |
| フォルダを開く | **⌘O** | 設定を開く | **⌘,** |

### 設定ファイルと環境変数

設定は `~/.config/vein/settings.json` に保存されます（**⌘,** の設定画面、または *Open Settings File* から直接編集できます）。

```json
{
  "theme": "dark",
  "font_size": 13.0,
  "font_family": "",
  "word_wrap": false,
  "vim_mode": false,
  "ownership_vision": true,
  "clone_lens": false,
  "ai_backend": "claude",
  "ai_model": "",
  "ai_tab": false,
  "tab_model": "claude-haiku-5-5",
  "verify_agent": true
}
```

| 環境変数 | 用途 |
| --- | --- |
| `VEIN_BLOOD` | 使用する `blood` コンパイラのパスを明示指定 |
| `VEIN_CLAUDE` | 使用する `claude` CLI のパスを明示指定 |
| `ANTHROPIC_API_KEY` | `ai_backend` が `"api"` のときに使う API キー |
| `VEIN_HOME` | `~/.config/vein/` の保存先ホームディレクトリを上書き（テスト隔離などに便利） |
| `VEIN_CURL` | API バックエンドが使う `curl` バイナリを上書き（既定: `/usr/bin/curl`） |

### CLI・ヘッドレス実行

`vein` バイナリはプロジェクトやファイルの直接起動に加え、テストやスクリーンショット撮影のためのヘッドレス実行に対応しています。

```sh
# プロジェクトフォルダ（またはプロジェクト内の特定ファイル）を開く
build/vein path/to/project
build/vein path/to/project/src/main.blood

# 非表示ウィンドウで自動セッションスクリプトを再生（アサーション失敗時は終了コード 1）
build/vein tests/sample --script tests/e2e/ownership.vein

# 実ウィンドウを表示したままスクリプトを再生
build/vein tests/sample --script tests/e2e/ownership.vein --live

# 指定したウィンドウサイズでスクリーンショットを撮影
build/vein tests/sample --shot out.png --size 1440x900
```

## AIの設定

Claude Code または Claude API から選べます。

| `ai_backend` | 使用するもの | 必要な準備 |
| --- | --- | --- |
| `claude`（既定） | Claude Code CLI（`claude -p --safe-mode`） | `claude` のインストールとサインイン |
| `api` | `curl` 経由の Anthropic Messages API 直接接続 | Vein を起動する環境での `ANTHROPIC_API_KEY` 設定 |

設定画面（**⌘,**）または **⇧⌘P** の *Switch AI Backend* から切り替えられます。`claude` が未インストールで `ANTHROPIC_API_KEY` が設定されている場合は、自動で `api` が既定になります。

- **モデル**: API バックエンドは既定で **Claude Opus 5.6**（`claude-opus-5-6`）を使用し、設定から **Sonnet 5.6**（`claude-sonnet-5-6`）や **Haiku 5.5**（`claude-haiku-5-5`）を選べます（*AI suggestions* の既定は低遅延な Haiku 5.5）。Opus 5.6 の利用には組織アカウントでの 30 日間データ保持が求められ、拒否されたリクエストに対する API のサーバー側フォールバックを有効にします。
- **ツールの権限制限**:
  - `claude` バックエンドの編集モードでは、エージェントはファイルの読み書きと `blood check`、`test`、`lint`、`map`、`show`、`guide` の実行のみ許可されます。Claude Code の `acceptEdits` モードで許可される基本的なファイル操作を除き、それ以外のシェルコマンドは拒否されます。読み取り専用の質問モードでは編集・書き込みツール自体が外されます。
  - `api` バックエンドでは Vein 自身のツールループが動作し、`read_file`、`list_files`、`search`、`blood`（`check` / `test` / `lint` / `map` / `show` / `guide` のみ許可）、編集モード時のみ `edit_file` と `write_file` を提供します。すべてのファイル操作は開いているプロジェクト配下に限定されます。

コードがモデルへ送信されるのは、エージェント、**⌘K**、AI コマンド、または *AI suggestions* を使ったときだけです。

## 🏗 仕組み

Vein はスレッドもロックも持たない **純粋状態＋シングルスレッド・イベントループ** 構成で設計されています。

```
Vein.app（約 3.0 MB のネイティブ Blood バイナリ＋AppKit メニュー連携）
├── ウィンドウ＆メインループ（src/main.blood, mac/menu.m）
│   ├── 純粋な Canvas 表示リストを macOS ネイティブビュー（ui / ui.app）へ再生
│   ├── --script と --shot で同じコードをヘッドレス駆動
│   └── ネイティブメニューバーと macOS IME カーソル位置を統合
├── 純粋なアプリケーション状態（src/model.blood, src/update.blood, src/buffer.blood）
│   ├── 外部環境へ触れずに App 状態を更新し、外部要求を Req キューへ積んで Ev で結果を受け取る
│   └── マルチカーソル UTF-8 バッファ・グループ化 Undo・Vim ステートマシン（src/vim.blood）
├── コンパイラ連携解析
│   ├── Ownership Vision（src/sight.blood）— 合成 move プローブ＋カナリアで blood lsp に所有権状態を照会
│   ├── Effect Map（src/effects.blood）— blood show --callers とシグネチャからサービス／エラー経路を構築
│   ├── Semantic Diff（src/semantic.blood）— 編集前後のソースから副作用・エラー・公開 API・clone・FFI を比較
│   ├── Derive Peek（src/peek.blood）— blood show --expanded から生成コードを取得
│   ├── Clone Lens（src/copies.blood）— blood lsp が解決した署名を読み、関数の写しで借用への置き換えを検証
│   ├── Failure Replay（src/replay.blood）— blood test --fuzz が見つけた入力を保存し、印を付けたプロジェクトの写しで実行を追跡
│   ├── Test Playground（src/play.blood）— 関数の needs に合うテスト用 layer を選び、プロジェクトの写しで実行してテストを生成
│   └── オフライン補完（src/complete.blood, src/flow.blood, src/offers.blood）— 型認識ドット補完、ゴーストテキスト提案、Blood-aware Tab
├── AI バックエンド（src/ai.blood, src/agent.blood）
│   ├── Claude Code の stream-json と Anthropic SSE を共通イベントへ統合
│   └── コンパイラ検証ループ（blood check → blood test、最大 3 回再試行）
├── 即時モード Canvas 描画（src/canvas.blood, src/paint*.blood, src/rows.blood）
│   └── 状態変化時にだけ矩形・テキスト・アイコン・ヒット領域の単純なリストを生成
└── ホストランタイム（src/host.blood）
    └── 子プロセス（blood lsp / blood CLI / git / claude / curl）・PTY シェル（pty / vt）・アトミック I/O をポーリング
```

## 🔒 セキュリティとプライバシー

1. **テレメトリ・バックグラウンド通信なし**: 利用状況の送信や勝手な外部通信は一切行いません。外部通信が発生するのは、エージェント・**⌘K**・AI コマンド・*AI suggestions* を利用したときだけです。
2. **プロジェクト内に閉じたツール境界**: `api` バックエンドのファイルツールはすべてパスを正規化して `inside_root` で検査し、開いているプロジェクト外のパスへのアクセスを遮断します。`blood` ツールも `check` / `test` / `lint` / `map` / `show` / `guide` に限定しています。`claude` バックエンドでも `--safe-mode` と明示的な `--tools` / `--allowedTools` で権限を絞ります。
3. **API キーをコマンドライン引数へ露出しない**: `api` バックエンドは `curl` の `--variable %ANTHROPIC_API_KEY --expand-header` を使って環境変数から直接ヘッダを展開するため、`ps` 等から見えるプロセス引数に API キーは残りません。
4. **アトミック書き込みと事前スナップショット**: ファイル保存は一時ファイル経由のアトミック書き込みで行い、クラッシュ時の破損を防ぎます。エージェント実行前にはプロジェクト内のファイルをスナップショット保持するため、ハンク単位の取り消しや実行前への一括復元を安全に行えます。
5. **起動する外部プログラム**: `blood`、`git`、`grep`、`cp`（プロジェクトの一時的な写しの作成）、`open`（リンクを開く操作と *Reveal in Finder*）、`trash`（*Move to Trash*）、AI 機能で使う `claude` または `curl` です。引数はすべてリストで渡し、文字列からシェルのコマンドを組み立てることはありません。シェルを起動するのは内蔵ターミナルだけで、ユーザー自身のログインシェルを使います。
6. **ネイティブコード**: Vein 自身のものは、メニューバーに *Settings* を追加し、フォルダ選択ダイアログを出す [`mac/menu.m`](mac/menu.m) だけです。依存パッケージでは、`ui` と `ui.app` がウィンドウ、`pty` がターミナル、`watch` とそれが使う `walk` がファイルの変更の検知、`diff` が C インターフェースのために使います。いずれも Blood 公式のパッケージで、`package.lock` で固定しています。

脆弱性の報告方法は [SECURITY.md](SECURITY.md) を参照してください。

## 🚧 制限事項

- `blood fmt` がまだ存在しないため、*Tidy Indentation* はインデントのみを整えます。
- リネームと *プロジェクト内置換* は意味解析ではなく単語単位で動作します。同じ名前が複数の用途で使われている場合は変更内容を確認してください。
- Ownership Vision はトップレベル関数とテストの `let` および引数を対象とし、パターン、ループ、クロージャ引数の名前は対象外です。開いているプロジェクトに属しエラーのないファイルで動作し、条件を満たさない場合はカーソル位置に理由を表示します。非常に長い関数では一部の文のみを解析します。
- Clone Lens が示すのは複製が起こりうる箇所で、実際の回数やコストではありません。実測には `blood profile --alloc` を使ってください。対象は、前面のファイルにある `.clone()`、`.to_owned()`、標準ライブラリの呼び出し、添字で値を取り出す `let` です。借用への置き換えは、エラーのないファイルのトップレベル関数とテストについて、1 箇所ずつ検証します。
- Failure Replay で入力を探せるのは、seed を受け取るテストだけです。ファイルや時計などのホストサービスを使うテストでは入力の探索と縮小ができないため、代わりに 500 通りの seed を試します。コンパイラのトレースには関数名しか含まれないので、行と値は、`dbg` の印を付けたプロジェクトの一時的な写しでテストを実行して調べます。写しは終了後に削除します。追跡の対象は、テスト本体と、名前から見つけた最大 40 個の関数です。表示するのは最後の 400 行で、`Show` のない型の値は省きます。相対パスの `.Path` 依存などで写しをコンパイルできない場合は、関数の一覧だけを表示します。
- Test Playground の対象はトップレベルの関数と、`型名.メソッド名` の形で書かれたメソッドで、1 回の実行は 20 秒までです。選べるのは引数を取らない layer だけで、標準ライブラリのうち実際の環境に触れる layer は除外します。テスト用 layer のないサービスを使う関数は、先に layer を用意する必要があります。ログは 200 件まで読み取り、先頭の 12 件を表示します。ログの確認には 0.0.29 以降のコンパイラが必要です。引数と確認項目は Blood のコードで書きます。値は、型の構成が分かればコードの形で、分からなければ `Show` で表示し、どちらもできなければ型名だけを示します。確認項目を提案するのは、`==` で比較できる短い値の場合です。相対パスの `.Path` 依存などで写しをコンパイルできない場合は実行できません。
- Blood-aware Tab は、関数の署名と、編集中の内容に対するコンパイラの診断をもとに候補を作ります。そのため `needs`・`fails` への追加と借用した値の変換は、入力を止めてから少し遅れて表示されます。補われる値（`0`、`""` など）は仮の値なので、書き換えて使ってください。宣言が見つからないエラー型など、判断できない場合は何も提案しません。別の namespace で `@sealed` にされた型については、コンパイラが受け付けないフィールド、メソッド、パターンを補いません。`catch` では代わりに `_` の分岐を補います。
- Effect Map は保存済みのファイルを読み込みます。呼び出し関係はコンパイラから取得し、呼び出し行はその関数内で名前が一致する最初の行を示します。ライブラリ内部の呼び出しは辿らず、`Result` から `?` で伝播されたエラーの発生元は追跡しません。
- Semantic Diff は各ファイル内で Blood のソースを比較します。トップレベル関数とメソッドを名前で対応づけるため、リネームやファイル間移動は削除と追加として表示されることがあります。変更行内の明示的な clone 呼び出しと、`extern service` および `@export` の名前付き FFI インポート・エクスポートを集計します。エイリアスの解決や実行時コピーの推定は行いません。
- Vim モードでは矩形選択、マクロ、マークに対応しておらず、`/` と `:s` は正規表現ではなくプレーンテキストで検索します。
- 1 ウィンドウにつき 1 プロジェクトを開きます。別のプロジェクトへ切り替えるには **⌘O** を使います。

## 🛠 Vein の開発

### 技術スタック

- **言語**: [Blood](https://blood-lang.org)（`package.blood`）
- **使用 Blood パッケージ**: `ui`, `ui.app`, `ui.tokens`, `vt`, `pty`, `syntax`, `fuzzy`, `diff`
- **ネイティブ macOS 連携**: メニューバーとフォルダ選択ダイアログのための最小限の Objective-C AppKit ブリッジ（`mac/menu.m`）

### ディレクトリ構成

```
vein/
├── package.blood              # パッケージ定義・FFI 設定・Blood 依存一覧
├── src/
│   ├── main.blood             # ウィンドウループ・CLI 引数・ヘッドレス --script / --shot 実行
│   ├── model.blood            # 純粋な App 状態・Req / Ev 定義
│   ├── update.blood           # イベント処理・タイマー・設定とセッションの永続化
│   ├── host.blood             # ノンブロッキングプロセス管理・PTY シェル・アトミックファイル I/O
│   ├── buffer.blood           # マルチカーソル対応 UTF-8 テキストエンジン・グループ化 Undo
│   ├── vim.blood              # Vim モーダル編集パーサ＆実行器
│   ├── sight.blood            # Ownership Vision（コンパイラへの move プローブ解析）
│   ├── effects.blood          # Effect Map（呼び出し・サービス／エラーグラフ）
│   ├── semantic.blood         # Semantic Diff（副作用・エラー・公開 API・clone・FFI）
│   ├── peek.blood             # Derive Peek（@derive の生成コード）
│   ├── copies.blood           # Clone Lens（複製・借用の表示と置き換えの検証）
│   ├── replay.blood           # Failure Replay（入力の探索・再実行・追跡・テスト化）
│   ├── play.blood             # Test Playground（layer の選択・仮想ファイル・実行・テスト化）
│   ├── offers.blood           # Blood-aware Tab（エラー処理・needs・defer・impl・derive の候補）
│   ├── ai.blood               # AI エージェント・⌘K インライン編集・Tab 補完・ストリーム処理
│   ├── agent.blood            # Messages API ツールループ＆プロジェクトルート境界チェック
│   ├── lsp.blood              # blood lsp クライアント
│   ├── complete.blood         # 型を踏まえたドット補完
│   ├── flow.blood             # オフラインゴーストテキスト提案（match 分岐・構造体フィールド・リネーム）
│   ├── canvas.blood           # 純粋な表示リストとヒット判定レイヤー
│   ├── paint*.blood           # フレーム・エディタ・パネル・Semantic Diff 描画
│   ├── settings.blood         # アプリ内設定画面
│   ├── cmd.blood              # コマンド一覧と macOS ショートカット定義
│   └── *_test.blood           # ユニットテスト（buffer / sight / effects / semantic / peek / copies / offers / replay / play / vim / settings / host / logic）
├── mac/menu.m                 # ネイティブ AppKit のメニューバーとフォルダ選択ダイアログ
├── tests/
│   ├── sample/                # Orbit サンプル Blood プロジェクト（voyage / logbook / vec2 / main）
│   ├── e2e/*.vein             # ヘッドレス E2E セッションテスト（28 スイート）
│   └── stub/                  # オフライン E2E 用の claude / curl スタブ
├── scripts/
│   ├── app.sh                 # build/Vein.app をビルド（--dev またはサイズ最適化リリース）
│   ├── test.sh                # ユニットテスト＋並列ヘッドレス E2E セッションテスト実行
│   ├── bench.sh               # サイズ・フレーム時間・起動時間・待機 CPU・メモリ計測
│   └── release.sh             # 署名・Apple 公証済みの dist/Vein-VERSION.dmg を作成
├── assets/icon.png            # アプリアイコン元画像
└── docs/                      # GitHub Pages サイト＆README スクリーンショット
```

### コマンド

```sh
scripts/test.sh                                   # ユニットテストと 20 件の E2E セッション（AI アカウント不要）
scripts/bench.sh                                  # ビルド済みアプリのサイズ、速度、メモリを計測
scripts/app.sh --dev                              # build/Vein.app の高速デバッグビルド
build/vein PROJECT --script FILE.vein             # 非表示ウィンドウでセッションを再生
build/vein PROJECT --shot out.png --size 1440x900 # スクリーンショットを撮影
NOTARY_PROFILE=vein-notary scripts/release.sh     # 署名・公証済み dist/Vein-VERSION.dmg を作成
```

## 🤝 コントリビュート

Issue と Pull Request を歓迎します。PR を出す前に `scripts/test.sh` を実行し、ユニットテストとヘッドレス E2E セッションがすべて通ることを確認してください。

特に助かること:
- 🐛 Ownership Vision・Effect Map・Semantic Diff の不具合報告やエッジケースの Blood コード
- ⌨️ Vim モードのモーション・コマンド拡充や操作性の改善
- 🧪 新しいヘッドレス `.vein` E2E テストシナリオの追加
- 📖 ドキュメントの改善（英語・日本語）

## 📄 ライセンス

MIT License です。詳しくは [LICENSE](LICENSE) をご覧ください。

## 🙏 謝辞

- Vein の開発言語・コンパイラ・ネイティブ UI 基盤である [Blood](https://blood-lang.org)
- 内蔵 AI コーディングエージェントを支える [Claude Code](https://claude.com/claude-code) および Anthropic Messages API
- README 構成の参考にした [CC Harness Studio](https://github.com/karamage/cc-harness-studio)

---

<div align="center">
  <a href="https://github.com/karamage/vein/issues">不具合を報告</a>
  ·
  <a href="https://github.com/karamage/vein/issues">機能を提案</a>
</div>
