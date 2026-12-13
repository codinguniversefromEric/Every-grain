# Rice Journey · 粒粒皆辛苦

[繁體中文](README.md) · [日本語](README_ja.md) · [Project website](https://codinguniversefromeric.github.io/Every-grain/en/) · [MIT License](LICENSE)

Need a quiet minute? Sit by the rice field. Rice Journey is an open-source Flutter app set in Taiwan’s rice paddies. Listen to wind, rain, and insects as the light changes, and follow the rice from transplanting to harvest.

<p>
  <img src="screenshots/screenshot_1_seedling.png" width="210" alt="Rice seedlings in a Taiwanese field by day">
  <img src="screenshots/screenshot_2_stormy.png" width="210" alt="Rain falling over the paddy and irrigation canal">
  <img src="screenshots/screenshot_4_night_time.png" width="210" alt="Fireflies over the rice field at night">
</p>

## What’s in the app

- **A field that changes with daylight and weather**, accompanied by wind, rain, and other field sounds.
- **Rice growth and a farming journal** for following the life of the crop and learning about Taiwanese rice.
- **Home-screen widgets on iOS and Android** for checking the field at a glance.

## Run locally

Use Flutter stable 3.44.0 or later with Dart 3.12.2 or a later 3.x version. Start an Android emulator or iOS simulator, or connect a development device. Use `flutter doctor` to check your toolchain and `flutter devices` to find your target.

```sh
git clone https://github.com/codinguniversefromEric/Every-grain.git
cd Every-grain
flutter pub get
flutter run
```

- **Weather and location.** The default setup uses Open-Meteo and falls back to coordinates in Miaoli, Taiwan, when location is unavailable. To test Taiwan’s Central Weather Administration data, use `flutter run --dart-define=CWA_API_KEY=your_key`.
- **iOS devices and widgets.** Select your signing team in Xcode. For widget testing, provision the same App Group for both targets and match it in the [Flutter widget configuration](lib/services/widget_service.dart).
- **Preview scenes quickly.** In debug mode, the wrench in the upper right switches the time of day, weather, and growth stage.

## Find your way around

| Path | What’s there |
| --- | --- |
| [lib/main.dart](lib/main.dart) | App entry point and the field screen |
| [lib/services/](lib/services/) | Crop simulation, weather, sound, persistence, and widget updates |
| [lib/visuals/](lib/visuals/) | Landscape, sky, water, and weather layers |
| [lib/widgets/](lib/widgets/) | Journal, rice plants, and other UI components |
| [lib/l10n/](lib/l10n/) | Traditional Chinese, English, and Japanese ARB files |
| [test/](test/) and [integration_test/](integration_test/) | Unit, widget, and device tests |
| [scripts/generate_audio.py](scripts/generate_audio.py) | Procedural audio generation script |

## Contribute

Bug reports, translation fixes, and code contributions are welcome. For bug reports, include the app version, device, and reproduction steps. [GitHub Issues](https://github.com/codinguniversefromEric/Every-grain/issues) · [Contributing guide](CONTRIBUTING.md)

Before opening a pull request, format the Dart files you changed and run:

```sh
flutter analyze
flutter test
```

For translations, edit the ARB files in [lib/l10n/](lib/l10n/) and run `flutter gen-l10n`. For changes to location, background audio, or home-screen widgets, test on the affected platform.

[Product vision](docs/PRODUCT_VISION.md) · [Release guide](docs/RELEASE_GUIDE.md) · [MIT License](LICENSE)
