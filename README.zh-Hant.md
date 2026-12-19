<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/screenshots/banner-dark.webp">
  <img src="docs/screenshots/banner-light.webp" width="100%" alt="XMDial — 在 Mac 上設定 Sony WH-1000XM6">
</picture>

<div align="center">

**[下載 Mac 版](https://kennardy.github.io/xmdial/zh-Hant/#install)** · [專案網站](https://kennardy.github.io/xmdial/zh-Hant/) · [使用指南](https://kennardy.github.io/xmdial/zh-Hant/#guides)

[English](README.md)&nbsp; [Deutsch](README.de.md)&nbsp; [Español](README.es.md)&nbsp; [Français](README.fr.md)&nbsp; [Italiano](README.it.md)&nbsp; [Português (Brasil)](README.pt-BR.md)&nbsp; [हिन्दी](README.hi.md)&nbsp; [日本語](README.ja.md)&nbsp; [한국어](README.ko.md)&nbsp; [Русский](README.ru.md)&nbsp; [简体中文](README.zh-Hans.md)&nbsp; **繁體中文**

</div>

# XMDial — 在 Mac 上設定 Sony WH-1000XM6

**不必拿出手機，就能調整耳機設定。** XMDial 是一款免費的 macOS 選單列 App。你可以切換降噪模式、調整環境音、設定十段等化器，還能在多點連線時切換音源。

**音量調得動，輕觸右耳罩兩下卻無法暫停音樂嗎？** XMDial 可以補送 Mac 漏接的播放、暫停、上一首和下一首指令。取下耳機時，也能協助自動暫停播放。過程中不必重新連接藍牙。 [檢查暫停與切換曲目的問題](https://kennardy.github.io/xmdial/zh-Hant/touch-controls/)

<p align="center">
  <img src="docs/screenshots/zh-Hant-home.png" width="328" alt="Mac 選單列中的聲音設定">
  <picture>
    <source media="(prefers-reduced-motion: reduce)" srcset="site/assets/screens/zh-Hant-gestures.webp">
    <img src="docs/screenshots/zh-Hant-gesture.gif" width="328" alt="XMDial 偵測到輕點兩下後送出播放或暫停指令，接著辨識向前滑動的手勢並切換到下一首。">
  </picture>
</p>

*畫面使用範例資料。手勢紀錄示範了先輕點兩下再向前滑動的過程。*

<details>
<summary>查看等化器、聆聽紀錄、多點連線音源與自動關機計時器</summary>

<p align="center">
  <img src="site/assets/screens/zh-Hant-eq.webp" width="328" alt="XMDial · 等化器">
  <img src="site/assets/screens/zh-Hant-stats.webp" width="328" alt="XMDial · 電池">
</p>
<p align="center">
  <img src="site/assets/screens/zh-Hant-sources.webp" width="328" alt="XMDial · 音訊來源">
  <img src="site/assets/screens/zh-Hant-power.webp" width="328" alt="XMDial · 電源">
</p>

</details>

<details>
<summary>如何在慣用的播放器中使用頭部追蹤？</summary>

在 macOS 14.2 或以上版本中，繼續使用你慣用的播放器。可以為整部 Mac 或指定的 App 開啟空間音訊。 將 XM6 設為立體聲輸出，開啟「空間音訊」。先選擇 App，再選「頭部追蹤」。面向正前方，按一下「重設正前方」。「固定」模式不用感測器。關閉空間音訊即可恢復一般聲音。

將「音場寬度」往右拖移，即可拉開 L 和 R 的距離。圖中顯示感測器量到的頭部轉角。XMDial 會預測等速轉頭的方向以減少藍牙延遲，突然轉頭時仍可能有延遲。

「固定」模式可拓寬立體聲音場，置中的人聲仍在原位。單聲道聲音維持不變。訊號穩定後才會開始追蹤。訊號短暫中斷時，會保留校正結果。將寬度調至 50% 以上，樂器在左右兩側的分離感會更明顯。

在「音訊校正」中，你可以測量延遲、手動調整，或選擇「還原 macOS 估計值」清除已儲存的值。校正有助於預測頭部轉動，藍牙延遲本身不變。

包含透過 XM6 播放的提示音與通話聲音。 會處理所選 App 的所有聲音。

<p align="center">
  <img src="site/assets/screens/zh-Hant-spatial.webp" width="328" alt="XMDial · 空間音訊">
</p>

</details>

如果 XMDial 對你有幫助，歡迎在 [GitHub](https://github.com/kennardy/xmdial) 上為這個專案按個星號。

## 安裝前先檢查這三項

1. 戴上耳機，在 Mac 上選擇 WH-1000XM6 作為立體聲輸出裝置，然後播放一首歌。如果使用多點連線，請確認目前是由這台 Mac 播放音樂。
2. 按一下 Mac 鍵盤上的播放／暫停鍵。如果按鍵也沒反應，請確認 macOS 目前控制的是哪個播放器。
3. 如果輕點耳罩時沒有提示音，請在 Sony | Sound Connect 中檢查[觸控感應器控制面板](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001856848.html)的設定。如果只有拿下耳機時無法暫停，請檢查[配戴偵測](https://helpguide.sony.net/mdr/2984/v1/en/contents/TP1001861255.html)並開啟取下耳機時暫停播放的選項。

XMDial 透過 Sony 獨立的控制通道接收手勢。當 Mac 疑似收不到藍牙影音遙控協定（AVRCP）的通知時，XMDial 會稍候片刻，確認系統是否已送出指令，再決定要不要補送，降低重複操作的機會。通話時會暫停控制。若是聲音斷斷續續，則需要另外排查。

打開「**手勢**」，輕點右耳罩兩下。「**透過 macOS**」代表已偵測到系統指令。「**XMDial**」代表 App 已補送指令。無法確認播放器狀態時，可能會顯示「**未傳送指令**」。

## 安裝方式（配備 Apple 晶片的 Mac，macOS 14 或以上版本）

<details>
<summary>1.1.0 版更新內容</summary>

- 在 macOS 14.2 或以上版本中，繼續使用你慣用的播放器。可以為整部 Mac 或指定的 App 開啟空間音訊。
- 將 XM6 設為立體聲輸出，開啟「空間音訊」。先選擇 App，再選「頭部追蹤」。面向正前方，按一下「重設正前方」。「固定」模式不用感測器。關閉空間音訊即可恢復一般聲音。
- 將「音場寬度」往右拖移，即可拉開 L 和 R 的距離。圖中顯示感測器量到的頭部轉角。XMDial 會預測等速轉頭的方向以減少藍牙延遲，突然轉頭時仍可能有延遲。
- 「固定」模式可拓寬立體聲音場，置中的人聲仍在原位。單聲道聲音維持不變。訊號穩定後才會開始追蹤。訊號短暫中斷時，會保留校正結果。將寬度調至 50% 以上，樂器在左右兩側的分離感會更明顯。
- 在「音訊校正」中，你可以測量延遲、手動調整，或選擇「還原 macOS 估計值」清除已儲存的值。校正有助於預測頭部轉動，藍牙延遲本身不變。

</details>

1. 請從 [Releases](https://github.com/kennardy/xmdial/releases) 下載 `XMDial-1.1.0-macOS-arm64.zip` 和對應的 `.sha256` 檔案。在下載項目所在的檔案夾中執行以下指令。如果驗證失敗，請停止安裝。

   ```sh
   shasum -a 256 -c XMDial-1.1.0-macOS-arm64.zip.sha256
   ```

2. 結束舊版 App，解壓縮後將 App 移到「應用程式」檔案夾。此版本使用臨時簽署（ad hoc），未經 Apple 公證。請參閱 [Apple 的說明](https://support.apple.com/en-us/102445)。如果系統警告有惡意軟體或 App 已損毀，請勿強制開啟。
3. 允許取用藍牙，然後按一下選單列的耳機圖示。請保留耳機出廠時的藍牙名稱。目前僅支援控制 WH-1000XM6，其他偵測到的機型只能檢視被動診斷資訊。

## 在 Mac 上調整耳機設定

- 切換降噪和環境音模式、調整環境音音量或加強人聲。也能選擇標準、BGM 或劇院模式，設定 Speak-to-Chat 和 DSEE Extreme，或切換多點連線的播放來源。
- 調整低音與十段等化器。儲存時會覆寫耳機上所選的自訂設定。
- 可設定取下耳機後 1 至 1440 分鐘自動關機。使用自訂時間時，請讓 Mac 保持喚醒，並維持 XMDial 連線。Sony 預設的 15 分鐘計時器可獨立運作。按下 ∞ 會停用耳機本身的自動關機功能，與 Mac 中斷連線後設定仍會保留。

## 使用指南

- [Mac 上的 Sony | Sound Connect 替代方案](https://kennardy.github.io/xmdial/zh-Hant/sony-sound-connect-mac/)
- [調整十段等化器](https://kennardy.github.io/xmdial/zh-Hant/equalizer/)
- [降噪與環境音](https://kennardy.github.io/xmdial/zh-Hant/noise-cancelling/)
- [變更自動關機時間](https://kennardy.github.io/xmdial/zh-Hant/auto-power-off/)
- [在 Mac 與 iPhone 之間切換](https://kennardy.github.io/xmdial/zh-Hant/multipoint/)

<a name="privacy"></a>

## 權限與隱私權

**空間音訊** — 需要取用系統音訊。聲音和動作資料只在這部 Mac 的記憶體中處理。只有在你主動開始自動測量時，XMDial 才會使用內建麥克風約 4 秒。音訊不會儲存或傳送，也不會使用相機。 啟動時預設關閉。App 列表和選擇只會留在記憶體中，結束程式時即清除。選擇瀏覽器會包含所有分頁。部分受保護的音訊串流和獨立音訊程序可能無法使用。校正後，輸出延遲值會依耳機與取樣率的組合分別儲存在這台 Mac 上。

剩餘播放時間會依實際耗電情形調整。XMDial 只計算戴著耳機在這台 Mac 上播放的時間。最近 30 天的紀錄儲存在本機，不會儲存曲名。App 會讀取篩選過的藍牙事件並使用非公開的 MediaRemote API。分享前可在「**設定 → 診斷**」預覽報告。只有手動檢查更新時才會向 GitHub 查詢版本。

為了避免重複傳送指令，XMDial 會讀取過去 6 小時的藍牙事件，之後即時查看新事件。App 不會儲存音訊，或傳送遙測資料和診斷報告。檢查更新時，GitHub 可以看到你的 IP 位址。App 不會自動下載或安裝更新。

## 一起改善 XMDial

你使用的是其他型號的 Sony 耳機嗎？請告訴我們耳機型號、韌體版本，以及你能協助測試的功能。不會寫程式也能參與。

歡迎提交 Pull Request，讓 XMDial 支援更多耳機型號、修正問題，或改善介面、翻譯和文件。

合併前，你需要同意將貢獻用於商業用途，且不參與收益分配。 [CLA 1.0 (EN)](CLA.md)

[建議支援新型號](https://github.com/kennardy/xmdial/issues/new?template=device_support.yml) · [新增裝置設定檔 (RU)](docs/adding-device-support.md) · [如何參與 (EN)](.github/CONTRIBUTING.md)

## 從原始碼建置（Xcode Command Line Tools、Swift 6.1 以上版本、Python 3）

```sh
scripts/test.sh
scripts/build.sh
scripts/package.sh v1.1.0
```

本專案與 Sony 無隸屬關係，個人與工作用途皆可免費使用。

## 授權與貢獻條款

[XMDial Community License 1.1 (EN)](LICENSE) · [CLA 1.0 (EN)](CLA.md) · [xmdial@icloud.com](mailto:xmdial@icloud.com)

此版本可在家中和工作場所免費使用。你可以依相同條款免費散布修改版，但須提供完整的對應原始碼並保留作者署名。銷售、收費提供使用權、整合至其他產品或製作不公開原始碼的衍生產品，均須另行取得書面許可。

依照 CLA，貢獻者保有著作權，並授權 XMDial 的建立者將貢獻用於不公開原始碼的版本、付費功能及訂閱服務。協議未約定支付權利金或分配收益。

以上僅為摘要，以英文全文為準。

[GitHub Issues](https://github.com/kennardy/xmdial/issues) · [SECURITY](SECURITY.md) · [CHANGELOG](CHANGELOG.md)
