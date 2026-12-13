# Rice Journey store listings

Use the title and full description on both stores. The subtitle, promotional text and keywords are for App Store Connect. The short description is for Google Play. Match each feature and screenshot to the build being listed.

[Apple product page guidance](https://developer.apple.com/app-store/product-page/) · [App Store Connect field limits](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information) · [Google Play field limits](https://support.google.com/googleplay/android-developer/answer/9859152)

## 繁體中文（台灣）

**Title**  
粒粒｜台灣稻田

**Subtitle**  
從插秧到收割，聽田間的自然聲音

**Keywords**  
水稻,農耕,白噪音,雨聲,蟲鳴,療癒,小工具,四季,田園

**Promotional text**  
今天的稻田是晴天還是下雨？聽聽田裡的風聲與蟲鳴，看看稻穗長到哪裡。也能把稻田加到手機主畫面。

**Short description**  
看台灣稻田從插秧到收割，聽風聲、雨聲與蟲鳴，也能在手機主畫面看稻子長大。

**Full description**

打開粒粒，看看今天的台灣稻田。從剛插下的秧苗到成熟的稻穗，田裡的光線和聲音會隨日夜與天氣變化。

・聽雨聲、風聲與蟲鳴，感受田間的日常。  
・翻開農事日誌，認識稻子從插秧到收割的過程。  
・把稻田小工具加到手機主畫面，隨手看看稻子長到哪個階段。

粒粒源於我對阿嬤和台灣稻田的回憶。下次打開便當時，也可以看看碗裡的米在收割前是什麼模樣。

## English

**Title**  
Rice Journey: Taiwan Rice Farm

**Subtitle**  
Nature Sounds & Field Widget

**Keywords**  
paddy,seedling,harvest,rain,insects,ambient,cozy,farming,weather,seasons,journal,growing,countryside

**Promotional text**  
See what the weather brings to your Taiwanese rice field today. Listen to the rain or insects, then add the field to your home screen.

**Short description**  
Watch a Taiwanese rice field grow, hear nature sounds and add a field widget.

**Full description**

Follow a Taiwanese rice field from transplanting to harvest. Stop by in the morning, at night or when it rains to see how the field changes.

• Listen to wind, rain and insects in the field.  
• Open the farming journal to learn how rice grows from young seedlings to ripe grain.  
• Add the rice field widget to your home screen and check how far the crop has grown.

Rice Journey grew out of memories of my grandmother and Taiwan’s rice fields. Next time you open your lunchbox, take a moment to see what the rice looked like before harvest.

## 日本語

**Title**  
Rice Journey｜台湾の田んぼ

**Subtitle**  
田植えから稲刈りまで、自然の音を聞く

**Keywords**  
稲作,雨音,虫の声,癒し,田園,四季,天気,ウィジェット

**Promotional text**  
今日の田んぼは晴れ、それとも雨？風や虫の声を聞きながら、稲の成長を眺めてみませんか。ホーム画面にも田んぼを置けます。

**Short description**  
田植えから稲刈りまで、台湾の田んぼを観察。雨音や虫の声を楽しみ、ホーム画面でも稲の成長を眺められます。

**Full description**

田植えから稲刈りまで、台湾の田んぼで稲の成長を見守るアプリです。朝と夜、晴れの日と雨の日で、田んぼの景色や音が変わります。

・雨音や風の音、虫の声に耳をすませてみましょう。  
・農作業の日誌を開いて、お米ができるまでの過程をたどれます。  
・ウィジェットをホーム画面に追加すると、稲の成長をひと目で確認できます。

祖母と台湾の田んぼの思い出から生まれたアプリです。お弁当を開いたとき、そのお米がどんなふうに育ったか、田んぼをのぞいてみませんか。

## Screenshot order

The [Flutter captures](../screenshots/) feed the [store artwork generator](../lib/main_aso_generator.dart). The exported files in [the screenshot folder](../website/assets/screenshots/) are numbered in upload order. Filenames with `_ios` are for iPhone, and the other numbered cards are Google Play compositions. The compositions use iPhone simulator captures of the shared Flutter field view.

| Frame | 繁體中文 | English | 日本語 |
| --- | --- | --- | --- |
| Terraces and seedlings | 這一口飯，從這裡開始 | Your lunch started here | ひと口のごはんは、ここから |
| Coastal storm | 收割以前，田裡下過的雨 | Before harvest, the rain | 収穫の前に、田んぼに降る雨 |
| Ripening rice in the valley | 從這裡，到你的便當 | From this field to your lunch | この田んぼから、お弁当へ |
| Plains at night | 夜深了，田裡還有聲音 | After dark, the field hums | 夜の田んぼに、虫の声 |
| After harvest | 收割後，田也歇一會 | After harvest, the field rests | 収穫を終え、田んぼもひと休み |

For a new capture, run the existing integration test from the repository root with an iOS simulator booted. Set its test location and grant the app location permission before capturing if a first-launch prompt appears.

```sh
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/screenshot_test.dart -d <simulator-id>
flutter run -d macos -t lib/main_aso_generator.dart
```

The generator previews the localized compositions and exports the selected platform into the screenshot folder. Confirm the output dimensions and export Google Play PNGs in RGB without an alpha channel before upload.

[Apple screenshot sizes](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications) · [Google Play asset requirements](https://support.google.com/googleplay/android-developer/answer/9866151)

## Time-of-day concept

Repeat the same field in daylight, in golden light just before sunset and at violet twilight. The cover pairs the last two exposures under 「太陽下山後，田裡亮了。」 Keeping the field and rice stage fixed makes the change in sky visible at carousel size. The color comes from the Flutter sky renderer.

```sh
flutter drive --dart-define=ASO_SKY_STUDY=true --driver=test_driver/integration_test.dart --target=integration_test/screenshot_test.dart -d <simulator-id>
```

The three `screenshots/aso_sky_*.png` files are the raw captures for this concept.
