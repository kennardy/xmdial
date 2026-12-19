<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/banner-dark.webp">
  <img src="docs/screenshots/banner-light.webp" width="100%" alt="XMDial — MacでSony WH-1000XM6を設定する">
</picture>

<div align="center">

**[Mac 版をダウンロード](https://kennardy.github.io/xmdial/ja/#install)** · [公式サイト](https://kennardy.github.io/xmdial/ja/) · [使い方ガイド](https://kennardy.github.io/xmdial/ja/#guides)

[English](README.md)&nbsp; [Deutsch](README.de.md)&nbsp; [Español](README.es.md)&nbsp; [Français](README.fr.md)&nbsp; [Italiano](README.it.md)&nbsp; [Português (Brasil)](README.pt-BR.md)&nbsp; [हिन्दी](README.hi.md)&nbsp; **日本語**&nbsp; [한국어](README.ko.md)&nbsp; [Русский](README.ru.md)&nbsp; [简体中文](README.zh-Hans.md)&nbsp; [繁體中文](README.zh-Hant.md)

</div>

# XMDial — MacでSony WH-1000XM6を設定する

**スマートフォンを取り出さずにヘッドホンを設定できます。** XMDialはmacOSのメニューバーから使える無料アプリです。ノイズキャンセリングの切り替え、外音取り込みの調整、10バンドイコライザーの設定、マルチポイント接続時の再生元の切り替えに対応しています。

**音量は変えられるのに、右側をダブルタップしても音楽が止まらない。** XMDialはMacに届かなかった再生・一時停止や曲送り・曲戻しの操作を補うことができます。ヘッドホンを外したときの自動一時停止にも対応しています。Bluetoothをつなぎ直す必要はありません。 [一時停止と曲送りの動作を確認する](https://kennardy.github.io/xmdial/ja/touch-controls/)

<p align="center">
  <img src="docs/screenshots/ja-home.png" width="328" alt="Macのメニューバーから音質を調整する画面">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="site/assets/screens/ja-gestures.webp">
    <img src="docs/screenshots/ja-gesture.gif" width="328" alt="XMDialがダブルタップを確認して再生・一時停止のコマンドを送り、続いてスワイプで次の曲に進む様子。">
  </picture>
</p>

*画面にはサンプルデータを使用しています。ジェスチャー履歴では、ダブルタップに続いて前方にスワイプする例を再現しています。*

<details>
<summary>イコライザー、再生履歴、マルチポイントの再生元、電源オフタイマーを見る</summary>

<p align="center">
  <img src="site/assets/screens/ja-eq.webp" width="328" alt="XMDial · イコライザー">
  <img src="site/assets/screens/ja-stats.webp" width="328" alt="XMDial · バッテリー">
</p>
<p align="center">
  <img src="site/assets/screens/ja-sources.webp" width="328" alt="XMDial · 再生元">
  <img src="site/assets/screens/ja-power.webp" width="328" alt="XMDial · 電源">
</p>

</details>

<details>
<summary>いつものプレーヤーでヘッドトラッキングを使うには？</summary>

macOS 14.2 以降では、いつものプレーヤーで空間オーディオを楽しめます。Mac 全体の音か、選んだアプリの音だけを処理できます。 ステレオ出力に XM6 を選び、「空間オーディオ」を開きます。アプリを選んでから「ヘッドトラッキング」を選び、正面を向いて「正面を設定」をクリックします。「固定」はセンサーなしで使えます。オフにすると通常の音に戻ります。

「音場の広さ」を右に動かすと L と R が離れます。図にはセンサーが測定した頭の向きが表示されます。XMDial は一定の速さでの回転を予測して Bluetooth の遅延を軽減します。急に向きを変えると遅れが生じることがあります。

「固定」では、中央のボーカルの位置を保ったままステレオの音場を広げます。モノラルの音は変わりません。信号が安定してからトラッキングを開始します。信号が一時的に途切れても、調整した正面の向きは維持されます。音場の広さを 50% より大きくすると、楽器の左右の広がりがよりはっきり感じられます。

「音声の遅延補正」で遅延を測定するか、手動で調整できます。「macOS の値に戻す」を選ぶと保存値が削除されます。補正値は頭の動きの予測に使われます。Bluetooth 自体の遅延は変わりません。

XM6 から聞こえる通知音や通話音声も含まれます。 選択したアプリのすべての音が処理されます。

<p align="center">
  <img src="site/assets/screens/ja-spatial.webp" width="328" alt="XMDial · 空間オーディオ">
</p>

</details>

XMDialがお役に立ちましたら、[GitHub](https://github.com/kennardy/xmdial)でスターを付けていただけるとうれしいです。

## インストール前に確認すること

1. ヘッドホンを装着し、Mac のステレオ出力に WH-1000XM6 を選んで曲を再生します。マルチポイント接続中は、どちらの機器が再生中か確認してください。
2. Mac のキーボードで再生／一時停止キーを押します。キーも効かない場合は、macOS が操作している再生アプリを確認します。
3. 操作音が鳴らない場合は、Sony | Sound Connect で[タッチセンサーの設定](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001856848.html)を確認します。外しても再生が続く場合は、[装着検出](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001861255.html)と自動一時停止の設定も確認してください。

XMDial はソニー独自の制御用チャンネルでジェスチャーを検出します。Mac が Bluetooth の再生制御（AVRCP）の通知を受け取れなくなったと判断すると、操作の重複を避けるために少し待ってから必要なコマンドを送ります。通話中は操作を休止します。音が途切れる場合は別途原因の切り分けが必要です。

「**ジェスチャー**」を開き、右側をダブルタップします。「**macOS経由**」はシステムのコマンドを検出したことを、「**XMDial**」はアプリがコマンドを送ったことを示します。再生状態を判断できない場合などは「**コマンド送信なし**」と表示されます。

## インストール方法（Apple シリコン搭載 Mac、macOS 14 以降）

<details>
<summary>バージョン 1.1.0 の新機能</summary>

- macOS 14.2 以降では、いつものプレーヤーで空間オーディオを楽しめます。Mac 全体の音か、選んだアプリの音だけを処理できます。
- ステレオ出力に XM6 を選び、「空間オーディオ」を開きます。アプリを選んでから「ヘッドトラッキング」を選び、正面を向いて「正面を設定」をクリックします。「固定」はセンサーなしで使えます。オフにすると通常の音に戻ります。
- 「音場の広さ」を右に動かすと L と R が離れます。図にはセンサーが測定した頭の向きが表示されます。XMDial は一定の速さでの回転を予測して Bluetooth の遅延を軽減します。急に向きを変えると遅れが生じることがあります。
- 「固定」では、中央のボーカルの位置を保ったままステレオの音場を広げます。モノラルの音は変わりません。信号が安定してからトラッキングを開始します。信号が一時的に途切れても、調整した正面の向きは維持されます。音場の広さを 50% より大きくすると、楽器の左右の広がりがよりはっきり感じられます。
- 「音声の遅延補正」で遅延を測定するか、手動で調整できます。「macOS の値に戻す」を選ぶと保存値が削除されます。補正値は頭の動きの予測に使われます。Bluetooth 自体の遅延は変わりません。

</details>

1. [Releases](https://github.com/kennardy/xmdial/releases) から `XMDial-1.1.0-macOS-arm64.zip` と対応する `.sha256` ファイルをダウンロードします。保存先で以下のコマンドを実行し、照合に失敗した場合はインストールを中止してください。

   ```sh
   shasum -a 256 -c XMDial-1.1.0-macOS-arm64.zip.sha256
   ```

2. 旧版を終了し、ZIP を展開してアプリを「アプリケーション」に移動します。アプリはアドホック署名で、Apple の公証は受けていません。[Apple の説明](https://support.apple.com/en-us/102445)を確認し、悪質なソフトウェアや破損に関する警告には従ってください。
3. Bluetooth の使用を許可し、メニューバーのヘッドホンアイコンをクリックします。Bluetooth 名は出荷時のままにしてください。操作できる機種は WH-1000XM6 のみです。他の機種では検出できた情報の確認に限られます。

## メニューバーでできること

- ノイズキャンセリングと外音取り込みの切り替え、声の聞き取りやすさの調整、標準・BGM・シネマの選択ができます。Speak-to-Chat、DSEE Extreme、マルチポイントの再生元も変更できます。
- 低音とイコライザーの 10 バンドを調整できます。保存するとヘッドホン側で選んだカスタム設定が上書きされます。
- 外してから電源が切れるまでの時間を 1～1440 分に設定できます。独自のタイマーを使う間は Mac をスリープさせず、XMDial の接続を維持してください。ソニー標準の 15 分は単独で機能します。∞ を選ぶと Mac との接続を切った後も自動電源オフは無効のままです。

## 使い方ガイド

- [Macで使えるSony | Sound Connectの代替アプリ](https://kennardy.github.io/xmdial/ja/sony-sound-connect-mac/)
- [10バンドイコライザーを調整する](https://kennardy.github.io/xmdial/ja/equalizer/)
- [ノイズキャンセリングと外音取り込み](https://kennardy.github.io/xmdial/ja/noise-cancelling/)
- [自動電源オフの時間を変更する](https://kennardy.github.io/xmdial/ja/auto-power-off/)
- [MacとiPhoneを切り替える](https://kennardy.github.io/xmdial/ja/multipoint/)

<a name="privacy"></a>

## アクセス権とプライバシー

**空間オーディオ** — システムオーディオへのアクセスが必要です。音声と動きのデータはこの Mac のメモリ内でのみ処理されます。内蔵マイクは自動測定を開始したときだけ約 4 秒間使用します。音声は保存も送信もされません。カメラは使用しません。 起動時はオフです。アプリの一覧と選択内容は終了するまでメモリに保持されます。ブラウザを選ぶと、そのタブも対象になります。保護された配信や別の音声プロセスでは利用できない場合があります。調整後の出力遅延の値は、ヘッドホンとサンプルレートの組み合わせごとにこの Mac に保存されます。

バッテリーの残り時間は実際の消費量に応じて補正されます。ヘッドホンを装着してこの Mac で再生した時間を数え、曲名を含まない直近 30 日分の履歴を Mac に保存します。XMDial は抽出した Bluetooth イベントと非公開の MediaRemote API を利用します。レポートは共有前に「**設定 → 診断**」で確認できます。GitHub での更新確認は手動です。

操作の重複を防ぐため、XMDial は過去 6 時間分の Bluetooth イベントを読み取り、その後は新しいイベントをリアルタイムで確認します。音声の保存は行わず、利用状況や診断レポートも送信しません。更新を確認すると、GitHub に IP アドレスが伝わります。更新のダウンロードとインストールは手動です。

## XMDial の開発にご協力ください

ソニーの別のヘッドホンをお使いですか？ 機種名、ファームウェアのバージョン、動作を確認できる機能をお知らせください。プログラミングの知識は不要です。

対応機種の追加や不具合の修正、画面表示・翻訳・ドキュメントの改善など、プルリクエストを歓迎します。

変更を取り込むには、収益の分配を伴わない商用利用への同意が必要です。 [CLA 1.0 (EN)](CLA.md)

[機種を提案する](https://github.com/kennardy/xmdial/issues/new?template=device_support.yml) · [デバイスプロファイルの追加方法 (RU)](docs/adding-device-support.md) · [開発に参加するには (EN)](.github/CONTRIBUTING.md)

## ソースからのビルド（Xcode Command Line Tools、Swift 6.1 以降、Python 3）

```sh
scripts/test.sh
scripts/build.sh
scripts/package.sh v1.1.0
```

ソニーとは独立したプロジェクトです。個人でも業務でも無料で利用できます。

## ライセンスと開発参加の条件

[XMDial Community License 1.1 (EN)](LICENSE) · [CLA 1.0 (EN)](CLA.md) · [xmdial@icloud.com](mailto:xmdial@icloud.com)

このバージョンは個人でも職場でも無料で利用できます。改変版は、完全なソースコードを添付し、著作者を明記したうえで、同じ条件で無償配布できます。販売、有料での提供、他製品への組み込み、ソースコードを非公開にした製品の作成には、別途書面による許可が必要です。

CLA に同意しても、著作権は提供者に残ります。XMDial の開発者は、提供された成果を非公開ソースの製品、有料機能、サブスクリプションにも利用できます。契約上、使用料の支払いや収益の分配はありません。

これは概要です。英語の原文が優先されます。

[GitHub Issues](https://github.com/kennardy/xmdial/issues) · [SECURITY](SECURITY.md) · [CHANGELOG](CHANGELOG.md)
