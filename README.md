<p align="center">
  <img src="images/ijairterm-logo-v6/lockup/ijairterm-lockup-1024.png" alt="IJAirTerm — FlashAir Web Terminal" width="520" />
</p>

# IJAirTerm v1.0.1 — FlashAir Web Terminal for IchigoJam

📖 **ドキュメント**: **README** | [ブラウザ画面・ボタン・設定ガイド (GUIDE.md)](GUIDE.md)

**IJAirTerm** は、東芝 **FlashAir（W-03 / W-04）** 単体を使って、モニターやキーボードを繋がずにパソコンやスマホのブラウザから **IchigoJam 実機** を無線で操作・プログラミングできる Web ターミナルシステムです。

FlashAir 内蔵の `fa.serial`（UART）・`fa.sharedmemory`・Lua HTTP CGI を使い、ESP32 等の外部 Wi-Fi マイコンなしで IchigoJam のシリアルコンソールをブラウザへ橋渡しします。

---

## 特長
- **完全 FlashAir 単体動作**：`sd_card/` の中身を FlashAir にコピーするだけで動作（ビルド不要）。
- **実機と同じ 8×8 ドット表示**：2KB の `font.bin` により、32×24 画面をブラウザの Canvas にドット絵再現。
- **PC・スマホ両対応 UI**：
  - PC：画面をクリックして矢印・ESC・BS・Enter・F1〜F5 キーで直接操作。
  - スマホ：1 行入力欄＋クイックボタン（`RUN` / `LIST` / `CLS` / `ESC` / `BS` / 矢印など）。
- **疑似スクリーンエディタ (`Edit:ON`) & ゲーム操作 (`Direct`)**：画面上の矢印移動・書き換え・Enter 送信に対応し、`RUN` で自動 `Direct`、`ESC` で自動復帰。
- **カタカナ・キャラ/絵文字キーパッド**：`font.bin` から描画したドット絵ボタンで半角カタカナ・グラフィック文字も入力可能。
- **ブラウザ設定 & SD管理 (`setup.html`)**：Wi-Fi 設定（`SD_WLAN/CONFIG`）・ボーレート変更・`.bas` の作成/アップロード/削除をブラウザから完結。
- **BASIC プログラム送信 & SD 読込**：FlashAir の `/bas` フォルダ内の `.bas` を一覧から読み込んで一括送信可能。

---

## 🎬 動作デモ動画（60秒）

https://github.com/user-attachments/assets/e98cfbbb-1073-4403-86e7-3cd4262f94cc

- ▶ ローカル/ダウンロード用: [ijairterm-demo-60s.mp4](images/ijairterm-demo-60s.mp4)

---

## ファイル構成（`sd_card/`）

FlashAir のルートディレクトリに `sd_card/` の中身をそのままコピーしてください。

```text
(FlashAir Root)/
├── index.html          # ブラウザ側 IchigoJam ターミナル UI
├── SD_WLAN/
│   ├── CONFIG          # IFMODE=1, LUA_RUN_SCRIPT=/ijairterm/bridge.lua 設定済み
│   └── List.htm        # ルート (/) アクセス時の /index.html 自動リダイレクト
├── ijairterm/
│   ├── bridge.lua      # 常駐 UART ⇔ SharedMemory ブリッジ (起動時 9600bps 自動切替)
│   ├── poll.lua        # 受信データ取得 CGI
│   ├── send.lua        # 送信データ書き込み CGI
│   ├── files.lua       # /bas ファイル一覧・取得 CGI
│   ├── setup.html      # ブラウザ設定 & SDファイル管理画面
│   ├── setup.lua       # 設定情報取得 CGI (?api=1)
│   ├── baud.txt        # ボーレート設定 (デフォルト: 9600)
│   └── font.bin        # IchigoJam 8x8 ドットフォント ROM (2048 bytes)
└── bas/
    ├── hello.bas       # サンプルプログラム
    └── treasure.bas    # ターン制 宝探しゲーム
```

> ⚠️ **注意**: `SD_WLAN` は PC 上で隠しフォルダになっていることがあります。既存の `SD_WLAN/CONFIG` を上書きする前にバックアップをおすすめします。

---

## ハードウェア配線

### パターンA：`Airio RP`（MTO-EV101）を使う場合（一番おすすめ）

Micro-USB 給電・3.3V レギュレータ・リセットスイッチ搭載の `Airio RP` なら、電源強化やハンダ付け不要でそのまま接続できます。

1. 基板右下のスライドスイッチ **`SW2`** を **上側（`3` 側 / `SPI->I2C&GPIO` 無効）** に切り替えます。
2. `Airio RP` の **Micro-USB** に USB 電源を繋ぎます。
3. 上側のピン列（`CN4`）と IchigoJam（基板 T なら右側 `CN3` 下部）をジャンパー線 3 本で繋ぎます：
   - `Airio RP` **`CMD`** ━━━ IchigoJam **`TXD`**（CN3 下から 2 番目）
   - `Airio RP` **`DAT0`** ━━━ IchigoJam **`RXD`**（CN3 一番下）
   - `Airio RP` **`GND`** ━━━ IchigoJam **`GND`**

<p align="center">
  <img src="images/connect.png" alt="IchigoJam T と Airio RP (FlashAir W-04) の接続例" width="360" />
</p>

### パターンB：サンハヤト `CK-35` など標準 SD カード変換基板を使う場合

余計なレベルシフタ IC がなく 3.3V 直結できるため安定します。

| SD スロットピン | 信号名 (SD) | FlashAir (`IFMODE=1`) | 接続先（IchigoJam / 電源） |
|---|---|---|---|
| **Pin 2** | CMD | UART **RX** | IchigoJam **`TXD`** |
| **Pin 7** | DAT0 | UART **TX** | IchigoJam **`RXD`** |
| **Pin 4** | VDD | **3.3V** | **外部 3.3V レギュレータ出力**（＋100µF コンデンサ推奨） |
| **Pin 3, 6** | VSS | **GND** | **外部電源 GND ＆ IchigoJam GND（共通）** |

> 💡 **電源について（重要）**: FlashAir は Wi-Fi 通信時に瞬間 **150〜200mA** ほど消費します。IchigoJam 本体の 3.3V 端子から直接給電すると電圧降下で不安定になりやすいため、USB 5V → 3.3V 三端子レギュレータ（AMS1117-3.3 等）からの別給電を強く推奨します。

### パターンC：JamToast を改造して使う場合

1. JamToast の裏側ピンヘッダ（CN3/CN4）のうち、SD スロットの **CMD / DAT0 / 3.3V（および CLK / CS）** に繋がるピンを曲げて浮かすか、パターンをカットして IchigoJam の SPI 信号から切り離します。
2. SD スロットの **Pin 2 (CMD)** を IchigoJam **`TXD`** に、**Pin 7 (DAT0)** を IchigoJam **`RXD`** にジャンパー線で接続します。
3. JamToast のユニバーサルエリアに 3.3V レギュレータ＋コンデンサを載せ、SD スロットの **Pin 4 (VDD)** へ給電します。

---

## 使い方

> 📖 ブラウザ画面のボタン操作・疑似スクリーンエディタ・`⚙ 設定` 画面の詳しい説明は **[ブラウザ画面・ボタン・設定ガイド (GUIDE.md)](GUIDE.md)** をご覧ください。

1. `sd_card/` の中身を FlashAir にコピーし、SD スロットに挿します。
2. **先に IchigoJam の電源を ON** にしてから、**FlashAir（SD スロット側 / Airio RP 等）の電源を ON（またはリセット）** にします（`bridge.lua` が起動時に自動で `115200bps` → `9600bps` へ切り替えます）。
3. PC またはスマホで Wi-Fi **`IJAirTerm`**（パスワード：`12345678`）に接続します。
   - ※ ご自宅のルーターに繋ぐ場合は `SD_WLAN/CONFIG` の `APPMODE=5` に変更し、`APPSSID` / `APPNETWORKKEY` を書き換えてください。
4. ブラウザで **`http://ijairterm/`**（または `http://192.168.0.1/` / `http://ijairterm.local/`）を開きます。
5. 右上のステータスが **`ONLINE`** になれば準備完了です！`LIST` や `RUN` を試してください。
6. もし高速通信で文字化け・取りこぼしが出る場合は、`/ijairterm/baud.txt`（または `⚙ 設定` 画面）で `9600` bps をお選びください。

> 💡 **大きなプログラム（20行以上）を `LIST` するときのコツ**：  
> RX バッファが 256 バイトのため、長いプログラムを `LIST` するときは上部の `Poll` スライダーを **`50ms`** にするか、**`LIST 10,150`** / **`LIST 160,290`** のように分けて表示すると確実に綺麗に読めます。

### `Poll` スライダー（画面更新間隔）の目安
| 設定値 | おすすめの場面 |
|---|---|
| **`50ms`** | 20行以上の長いプログラムを `LIST` するとき / 画面変化を細かく見たいとき |
| **`80ms`〜`100ms`** | 普段のプログラミング・文字入力・文字編集（標準） |
| **`120ms`〜`150ms`** | `Direct` モードでゲーム（`INKEY()` 等）を遊ぶとき / `ESC` やキー反応を軽くしたいとき |

> 📝 **プログラム実行（`RUN`）と終了後の操作について**：  
> - `RUN` を実行すると自動で `Direct` モードに切り替わります（手打ちで `run` + `Enter` したときも同様です）。
> - `END` や最終行到達でプログラムが**正常終了したあと**は、`Direct` のままになっています（`OK` だけではプログラム内の `?"OK"` 表示と区別できないため）。そのまま `run` や `list` を打つこともできますが、画面編集（`Edit:ON`）に戻したいときは上部の **`Direct`** ボタンを 1 回押すか **`ESC`** を押してください。
> - `Break`（`ESC`）後やゲーム終了後に `Edit:ON` で入力するときは、画面上の文字が残っている行で `Enter` を押すとその文字も一緒に送信されてしまうため、**空いている下の行へ移動するか `CLS` してから** 入力してください。

---

## `SD_WLAN/CONFIG` 設定例（`APPMODE=4` / `5` / `6`）

> ※ 実際のカードに書き込む際は、元々入っている **`VERSION=`** と **`CID=`** の行を残したまま変更してください。また、以下共通で `IFMODE=1` と `LUA_RUN_SCRIPT=/ijairterm/bridge.lua` が必要です。

### 1. `APPMODE=4`（AP モード：外出先・ルーターなしで直接接続）
FlashAir 自身が親機（`IJAirTerm`）になります。
```ini
APPMODE=4
APPNAME=ijairterm
APPSSID=IJAirTerm
APPNETWORKKEY=12345678
IFMODE=1
LUA_RUN_SCRIPT=/ijairterm/bridge.lua
```
- 接続先：Wi-Fi `IJAirTerm`（パス `12345678`） → `http://ijairterm/` または `http://192.168.0.1/`

### 2. `APPMODE=5`（ステーションモード：自宅ルーターに接続）
自宅の Wi-Fi ルーター（例：`buffalo`）に参加します。PC/スマホがネットに繋がったまま使えます。
```ini
APPMODE=5
APPNAME=ijairterm
APPSSID=buffalo
APPNETWORKKEY=ご自宅Wi-Fiのパスワード
IFMODE=1
LUA_RUN_SCRIPT=/ijairterm/bridge.lua
```
- 接続先：PC/スマホも同じ `buffalo` に繋いだ状態で `http://ijairterm/`（開かない場合はルーターが割り当てた IP アドレス）

### 3. `APPMODE=6`（インターネット同時接続モード：AP ＋ ルーターブリッジ）
FlashAir が親機（`IJAirTerm`）になりつつ、自宅ルーター（`BRGSSID=buffalo`）にも接続します。
```ini
APPMODE=6
APPNAME=ijairterm
APPSSID=IJAirTerm
APPNETWORKKEY=12345678
BRGSSID=buffalo
BRGNETWORKKEY=ご自宅Wi-Fiのパスワード
IFMODE=1
LUA_RUN_SCRIPT=/ijairterm/bridge.lua
```
- 接続先：Wi-Fi `IJAirTerm`（パス `12345678`）に繋ぎつつインターネット側とも通信可能 → `http://ijairterm/` または `http://192.168.0.1/`

---

## 更新履歴
- **v1.0.1**:
  - 矢印キー（`←` / `→` / `↑` / `↓`）でのカーソル移動が文字のない空白領域へ進まないよう、各行の文字末尾の次までに制限
  - 起動時の `115200bps` → `BPS 9600` 切り替え時の入力バッファゴミ文字クリア処理を追加（初回 `CLS` の `Syntax error` 解消）
  - `bridge.lua` の UART RX 1ループあたりの読み取り上限を 64 → 256 バイトへ拡大
- **v1.0.0**:
  - 初回リリース

---

## 参考リンク・あとがき
- **FlashAir Developers（有志による公式ドキュメントアーカイブ）**: https://flashair-developers.github.io/website/
- **FlashAir 開発者向け非公式 wiki**: https://seesaawiki.jp/flashair-dev/

> ※ 東芝 FlashAir や Airio RP はすでに生産終了（ディスコン）となっており現在では入手が難しくなっていますが、SD カードサイズの中に Wi-Fi と Lua 実行環境・UART まで詰まった本当に夢のある名機です。いつかまた FlashAir のような楽しい製品が再販・復活してくれることを願っています！

---

## ライセンス・著作権・着想元について
- IJAirTerm は Lua スクリプトも HTML/JavaScript も **100% 新規オリジナル実装** であり、**MIT License** で公開しています（`LICENSE` 参照）。
- `ichigojam-term-esp32`（ESP32 C++）のソースコードは一切流用していませんが、[tomos2027/ichigojam-term-esp32](https://github.com/tomos2027/ichigojam-term-esp32) を「ブラウザからシリアル経由で IchigoJam を操作する」コンセプトの着想元として参考にさせていただきました（※本プロジェクトは FlashAir / Lua 向けに完全新規実装しています）。
- 同梱の `ijairterm/font.bin` は IchigoJam 互換の 8×8 ビットマップフォントデータ（[IchigoJam](https://ichigojam.net/) / jig.jp）を使用しています。

---

## ⚠️ 免責事項（Disclaimer）
本ソフトウェアおよびドキュメントは **現状のまま（AS-IS）** 提供され、動作の完全性・安全性・特定目的への適合性を保証するものではありません。本プロジェクトを使用したことにより生じた機器の故障・データの消失・通信トラブルその他いかなる損害についても、作者および関係者は一切の責任を負いません。すべて **利用者ご自身の責任** においてご利用ください。

- **生成 AI の利用について**：本プロジェクトのソースコード・ドキュメント・設定ツール等の作成には生成 AI を利用しています。内容をご確認のうえ、自己責任でご利用ください。
