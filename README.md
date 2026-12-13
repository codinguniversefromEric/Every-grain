# 粒粒皆辛苦 · Rice Journey

[English](README_en.md) · [日本語](README_ja.md) · [專案網站](https://codinguniversefromeric.github.io/Every-grain/) · [MIT 授權](LICENSE)

想安靜一下，就來田裡坐坐。《粒粒皆辛苦》是一款以台灣稻田為主題的開源 Flutter App。聽風、雨和蟲鳴，看田裡的光線隨日夜變化，也能一路看著稻子從插秧長到收割。

<p>
  <img src="screenshots/screenshot_1_seedling.png" width="210" alt="白天的稻田與秧苗">
  <img src="screenshots/screenshot_2_stormy.png" width="210" alt="雨落在稻田與水渠上">
  <img src="screenshots/screenshot_4_night_time.png" width="210" alt="入夜後的稻田與螢火蟲">
</p>

## App 裡有什麼

- **隨天氣與日夜變化的稻田**，搭配風聲、雨聲與田野環境音。
- **稻作模擬與農事日誌**，可以觀察生長階段、認識台灣的稻作與品種。
- **iOS 與 Android 主畫面小工具**，可以在主畫面看看田裡的變化。

## 在本機執行

準備 Flutter stable 3.44.0 以上（內含 Dart 3.12.2 以上的 3.x 版本），以及 Android 模擬器、iOS 模擬器或一台開發用手機。用 `flutter doctor` 檢查工具鏈，用 `flutter devices` 確認目標裝置。

```sh
git clone https://github.com/codinguniversefromEric/Every-grain.git
cd Every-grain
flutter pub get
flutter run
```

- **天氣與定位**：預設透過 Open-Meteo 取得天氣，使用苗栗座標作為無法取得定位時的預設位置。若要測試中央氣象署資料，可用 `flutter run --dart-define=CWA_API_KEY=your_key`。
- **iOS 實機與小工具**：在 Xcode 選擇自己的簽署團隊。測試小工具時，App 與小工具須使用同一個已佈建的 App Group，並和 [Flutter 端的 App Group 設定](lib/services/widget_service.dart)一致。
- **快速預覽場景**：Debug 模式的右上角扳手可切換時段、天氣和生長階段。

## 程式碼導覽

| 路徑 | 內容 |
| --- | --- |
| [lib/main.dart](lib/main.dart) | App 入口與稻田主畫面 |
| [lib/services/](lib/services/) | 稻作模擬、天氣、音效、存檔與小工具更新 |
| [lib/visuals/](lib/visuals/) | 地景、天空、水面與天氣視覺圖層 |
| [lib/widgets/](lib/widgets/) | 農事日誌、稻株與其他介面元件 |
| [lib/l10n/](lib/l10n/) | 繁體中文、英文與日文的 ARB 翻譯檔 |
| [test/](test/) 和 [integration_test/](integration_test/) | 單元測試、Widget 測試和裝置測試 |
| [scripts/generate_audio.py](scripts/generate_audio.py) | 程式化音效的生成腳本 |

## 貢獻

歡迎回報問題、修正文案與翻譯，或提出程式修改。回報問題時，請附上版本、裝置與重現步驟。[GitHub Issues](https://github.com/codinguniversefromEric/Every-grain/issues) · [貢獻指南](CONTRIBUTING.md)

送出 Pull Request 前，請格式化有修改的 Dart 檔案，並執行：

```sh
flutter analyze
flutter test
```

如有修改翻譯，請更新 [lib/l10n/](lib/l10n/) 內的 ARB 檔並執行 `flutter gen-l10n`。涉及定位、背景音效或主畫面小工具的修改，請在受影響的平台測試。

[產品願景](docs/PRODUCT_VISION.md) · [發布指南](docs/RELEASE_GUIDE.md) · [MIT 授權全文](LICENSE)
