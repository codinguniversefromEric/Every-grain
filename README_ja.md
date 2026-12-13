# Rice Journey · 粒粒皆辛苦

[繁體中文](README.md) · [English](README_en.md) · [プロジェクトサイト](https://codinguniversefromeric.github.io/Every-grain/ja/) · [MIT ライセンス](LICENSE)

田んぼで、静かなひと息を。Rice Journey は、台湾の田んぼを舞台にしたオープンソースの Flutter アプリです。風や雨、虫の声を聞きながら、移り変わる光と、田植えから収穫までの稲の成長を眺められます。

<p>
  <img src="screenshots/screenshot_1_seedling.png" width="210" alt="昼の田んぼと稲の苗">
  <img src="screenshots/screenshot_2_stormy.png" width="210" alt="田んぼと用水路に降る雨">
  <img src="screenshots/screenshot_4_night_time.png" width="210" alt="夜の田んぼを飛ぶホタル">
</p>

## アプリでできること

- **昼夜や天気とともに変化する田んぼ**で、風や雨、虫の声を聞けます。
- **稲の成長と農作業の日誌**を通して、台湾の稲作や品種を知ることができます。
- **iOS と Android のホーム画面ウィジェット**で、田んぼの様子をひと目で確認できます。

## ローカルで実行

Dart 3.12.2 以上の 3.x を含む Flutter stable 3.44.0 以降を用意し、Android エミュレーターか iOS シミュレーターを起動するか、開発用端末を接続してください。環境は `flutter doctor`、実行先は `flutter devices` で確認できます。

```sh
git clone https://github.com/codinguniversefromEric/Every-grain.git
cd Every-grain
flutter pub get
flutter run
```

- **天気と位置情報**：標準設定では Open-Meteo を使い、位置情報が取得できない場合は台湾・苗栗の座標を使います。台湾の中央気象署のデータを試すには `flutter run --dart-define=CWA_API_KEY=your_key` を実行します。
- **iOS 実機とウィジェット**：Xcode で自分の署名チームを設定します。ウィジェットを試す場合は両方のターゲットに同じ App Group を設定し、[Flutter 側の設定](lib/services/widget_service.dart)もそろえます。
- **シーンの確認**：デバッグモードの右上にあるレンチから、時刻・天気・成長段階を切り替えられます。

## コードの構成

| パス | 内容 |
| --- | --- |
| [lib/main.dart](lib/main.dart) | アプリの起点と田んぼの画面 |
| [lib/services/](lib/services/) | 稲作シミュレーション、天気、音、保存、ウィジェット更新 |
| [lib/visuals/](lib/visuals/) | 風景、空、水面、天気の描画 |
| [lib/widgets/](lib/widgets/) | 日誌や稲などの UI 部品 |
| [lib/l10n/](lib/l10n/) | 繁体字中国語、英語、日本語の ARB ファイル |
| [test/](test/) と [integration_test/](integration_test/) | 単体テスト、ウィジェットテスト、端末テスト |
| [scripts/generate_audio.py](scripts/generate_audio.py) | 環境音の生成スクリプト |

## コントリビューション

バグ報告、翻訳の修正、コードの改善を歓迎します。バグ報告にはバージョン、端末、再現手順を添えてください。[GitHub Issues](https://github.com/codinguniversefromEric/Every-grain/issues) · [貢献ガイド](CONTRIBUTING.md)

Pull Request を作成する前に、変更した Dart ファイルを整形して確認を行います。

```sh
flutter analyze
flutter test
```

翻訳を変更した場合は [lib/l10n/](lib/l10n/) の ARB ファイルを編集し、`flutter gen-l10n` を実行します。位置情報、バックグラウンド音声、ホーム画面ウィジェットに関する変更は、対象のプラットフォームで確認してください。

[プロダクトビジョン](docs/PRODUCT_VISION.md) · [リリースガイド](docs/RELEASE_GUIDE.md) · [MIT ライセンス](LICENSE)
