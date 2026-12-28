<p align="center">
  <img src="images/ijairterm-logo-v6/lockup/ijairterm-lockup-1024.png" alt="IJAirTerm" width="420" />
</p>

# ブラウザ画面・ボタン・設定ガイド

[← README に戻る](README.md)

---

## 1. メイン画面（ターミナル＆プログラム操作）

<p align="center">
  <img src="images/webmain.png" alt="IJAirTerm メイン画面" width="560" />
</p>

### 上部ツールバー
- **`ONLINE` / `DISCONNECTED` バッジ**: FlashAir（`bridge.lua`）との通信状態を表示します。
- **配色切替（`White` / `Green` / `Amber`）**: 画面の文字色を変更します。
- **`Poll` スライダー（`30ms` 〜 `300ms`）**: ブラウザが FlashAir から受信データを読みに行く間隔を調整します（デフォルト `80ms`〜`90ms`）。ゲーム操作の反応を軽くしたいときは少し大きめ（`120ms`〜`150ms`）にすると快適です。設定値はブラウザに自動保存されます。
- **`Edit:ON` / `Direct` ボタン**:
  - **`Edit:ON`（緑・編集モード）**: 疑似スクリーンエディタとして動作します。矢印キーや画面クリックでカーソルを動かして文字を書き換え、`Enter` を押すとその行全体が IchigoJam に送信されます。
  - **`Direct`（ゲーム操作モード）**: `RUN` ボタンを押すと自動で切り替わります（カーソル点滅は非表示）。矢印キーなどの入力が即座に IchigoJam（`INKEY()` 等）へ送られます。`ESC` を押すと自動で `Edit:ON` に戻ります。
- **`Clear View`**: ブラウザ側の表示画面だけを消去します（IchigoJam 本体のプログラムは消えません）。
- **`Copy Screen`**: 表示されている 32×24 画面のテキストをクリップボードへコピーします。
- **`⚙ 設定`**: FlashAir 設定 & SD 管理ページ（`setup.html`）を開きます。

### 入力欄・クイック操作ボタン
- **1行入力欄（`↵` ボタン）**: スマホ等から 1 行入力して送信できます。
- **コマンドボタン**:
  - **`RUN`**（緑）: プログラムを実行（自動で `Direct` モードに切替）
  - **`LIST`**: IchigoJam に保存されているプログラムを一覧表示（※20行以上の大きなプログラムは `Poll` スライダーを **`50ms`** にするか、`LIST 10,150` / `LIST 160,290` のように分けて表示すると確実に綺麗に読めます）
  - **`CLS`**: IchigoJam の画面を消去
  - **`ESC`**（赤）: 実行中のプログラムを強制停止（キューを待たず即時送信・自動で `Edit:ON` に復帰）
  - **`BS`**: 1文字削除（Backspace）
- **矢印・記号ボタン（`←` `↑` `↓` `→` `"` `:` `?` `↵`）**: スマホやタブレットからでもカーソル移動やよく使う記号をワンタップで入力できます。PC キーボードの矢印キーやファンクションキー（`F1`:CLS / `F2`:LIST / `F3`:RUN / `F4`:FILES / `F5`:SAVE 0）にも対応しています。
- **特殊キーパッド（`閉じる` / `ｶﾀｶﾅ` / `ｷｬﾗ/絵文字`）**:
  - **`ｶﾀｶﾅ`**: 半角カタカナ（`0xA1..0xDF`）を `font.bin` のドット絵ボタンで一覧表示し、タップで入力できます。
  - **`ｷｬﾗ/絵文字`**: IchigoJam 独自のグラフィック・絵文字（`0x80..0x9F` / `0xE0..0xFF`）をそのままのドット絵から選んで入力できます。

### BASIC プログラム送信 / FlashAir SD (`/bas`)
- **`-- /bas 読込 --` → `読込`**: FlashAir の `/bas` フォルダに入っている `.bas` ファイルをテキストエリアへ読み込みます（`hello.bas`、`treasure.bas` 等）。
- **`一括送信`**: テキストエリア内の複数行プログラムを 1 行ずつ順番に IchigoJam へ送信して登録します。

---

## 2. FlashAir 設定 & SD 管理画面（`⚙ 設定`）

メイン画面右上の **`⚙ 設定`** ボタン（`/ijairterm/setup.html`）を押すと開きます。左上の **`← IJAirTerm 画面へ戻る`** でいつでもメイン画面に戻れます。

### ① BASIC プログラム管理（`/bas`）

<p align="center">
  <img src="images/setting1.png" alt="BASICプログラム管理" width="600" />
</p>

- **PCからアップロード**: パソコン内の `.bas` や `.txt` ファイルを選んで FlashAir の `/bas/` フォルダへ直接保存します。
- **ブラウザ上で新規作成 / 編集して保存**: ファイル名（例：`game.bas`）と本文を入力して `/bas に保存` を押すと、SD カードを抜き差しせずに保存できます。
- **ファイル一覧（`読込` / `削除`）**: 保存済みの `.bas` ファイルを呼び出して編集したり、不要なファイルを削除できます。

### ② ボーレート設定（`/ijairterm/baud.txt`）

<p align="center">
  <img src="images/setting2.png" alt="ボーレート設定" width="600" />
</p>

- FlashAir と IchigoJam 間の通信速度（`9600` / `38400` / `115200` bps）を切り替えます。
- FlashAir の Lua 処理が安定して取りこぼしのない **`9600 bps`（推奨・安定）** を標準としています。変更後は **FlashAir（SD スロット側）の電源を入れ直す（またはリセット）** と反映されます。

### ③ Wi-Fi 設定（`/SD_WLAN/CONFIG`）

<p align="center">
  <img src="images/setting3.png" alt="Wi-Fi設定" width="600" />
</p>

- **`APPMODE`**:
  - `4`: AP モード（ルーターなしで FlashAir 自身が親機になる）
  - `5`: ステーションモード（自宅 Wi-Fi に接続し、PC がネットに繋がったまま使える）
  - `6`: 同時接続モード（AP ＋ 自宅 Wi-Fi ブリッジ）
- **`APPNAME` / `APPSSID` / `APPNETWORKKEY` / `APPAUTOTIME`**: mDNS ホスト名（例：`ijairterm` → `http://ijairterm.local/`）や SSID、パスワード、自動切断タイマー（`0` で無制限）を設定できます。
- カード固有の **`VERSION=` と `CID=` は自動で保持** され、パスワード欄が空欄（伏せ字 `***` のまま）の場合は上書きを防ぐ安全チェックが入ります。

### ④ IJAirTerm システム更新

<p align="center">
  <img src="images/setting4.png" alt="IJAirTerm システム更新" width="600" />
</p>

- SD カードをパソコンに挿し直さなくても、ブラウザから `index.html`（`/`）や `*.lua` / `setup.html`（`/ijairterm`）、`List.htm`（`/SD_WLAN`）を上書きアップデートできます。
