## TÜRKÇE
**RVGL Garage**, Time Trial ve Practice modlarında kullandığınız araç hakkındaki tüm önemli bilgileri doğrudan oyun ekranında gösteren bir Lua modudur. Aracın görselini, adını, klasörünü, maksimum hızını, hızlanmasını, sınıfını, motor tipini, yol tutuşunu ve direksiyon tepkisini görüntüler. Maksimum hız değerini oyun ayarlarınızda seçtiğiniz hız birimine (MPH, KPH veya FPM) göre otomatik olarak dönüştürür. Ayrıca aracınızın mevcut rengini ve toplam renk seçeneklerini görebilir, **C** tuşuyla rengini değiştirebilir ve **X** tuşuyla bilgi panelini açıp kapatabilirsiniz.

Mod, Changeling hilesi kullanıldığında değişen aracı otomatik olarak takip eder. Geri sayım sırasında ve oyun menüleri açıkken paneli gizleyerek ekranın gereksiz yere kapanmasını önler. Son kullandığınız aracı hatırlar ve menüye döndüğünüzde yeniden seçer. Türkçe dâhil 20 dil desteği sunar ve kendine ait bitmap yazı tipi sayesinde özel karakterleri doğru görüntüler. Performans açısından hafif tasarlanmıştır; panel yalnızca araç, renk, dil veya hız birimi değiştiğinde yeniden oluşturulur. Araç istatistikleri, her aracın `parameters.txt` dosyasından okunur; dolayısıyla oyun içi derecelendirmeleri değil, dosyada tanımlanan değerleri gösterir. Çok oyunculu modda test edilmemiştir ve çeviriler için ana dili ilgili dil olan oyuncuların katkıları memnuniyetle karşılanır.

### Gereksinimler

Bu mod için **RVGL Lua Modloader** gerekir. İndirmek için: https://www.revoltworld.net/dl/rvgl-lua-modloader/

Panelin çerçevesi ve araç görseli için **Custom GUI Utility** scripti (`mods/custom_gui_utility.lua`) gerekir. Bu dosya bu depoda yoktur; ayrıca indirilmelidir.

Panelin bitmap yazı tipi DejaVu Sans Bold'dan üretilmiştir. DejaVu lisansı izin vericidir ve MIT ile uyumludur; lisans metni `mods/fonts/DejaVuSans-LICENSE.txt` dosyasındadır.

### Kurulum

1. RVGL oyun klasörünü bulun. Bu, `rvgl.exe` dosyasının bulunduğu klasördür.
2. Bu depodaki `mods` klasörünü oyun klasörüne kopyalayın. Oyun klasöründe zaten bir `mods` klasörü varsa iki klasörü birleştirin.
3. Oyunu başlatın. Mod yükleyici artık bir script daha yüklemelidir.

Modun `mods` klasöründe bulunması gereken dosyalar:

- `rvgl_garage.lua` — mod scripti
- `images/panel_font.png` — panelin bitmap yazı tipi
- `images/panel_icons.png` — panel simgeleri
- `images/spruwire_white.png` — `custom_gui_utility.lua` dosyasının kullandığı çerçeve görseli
- `fonts/DejaVuSans-Bold.ttf` — panel bitmap atlasının üretildiği DejaVu Sans Bold yazı tipi
- `fonts/DejaVuSans-LICENSE.txt` — DejaVu yazı tipi lisansı

### Kaldırma

1. Oyunu kapatın.
2. Oyunun `mods` klasöründen şu dosyaları silin:
   - `mods/rvgl_garage.lua`
   - `mods/rvgl_garage_car.txt` (modun oluşturduğu araç kaydı)
   - `mods/images/panel_font.png`
   - `mods/images/panel_icons.png`
3. `mods/images/spruwire_white.png`, `mods/fonts/DejaVuSans-Bold.ttf` ve `mods/fonts/DejaVuSans-LICENSE.txt` dosyalarını yalnızca başka bir mod kullanmıyorsa silin. `mods/custom_gui_utility.lua` dosyası bu depoya ait değildir; başka bir mod kullanmıyorsa onu da silebilirsin.
4. Oyunu başlatın. Panel artık görünmez.

## ENGLISH
**RVGL Garage** is a Lua mod that displays all the important information about your current car directly on the game screen in Time Trial and Practice modes. It shows the car's image, name, folder, top speed, acceleration, class, engine type, handling, and steering response. The top speed is automatically converted to match the speed unit selected in your game settings (MPH, KPH, or FPM). You can also see the car's current color and the total number of available color options, change its color using the **C** key, and toggle the information panel using the **X** key.

The mod automatically tracks car changes when using the Changeling cheat. It hides the panel during countdowns and while game menus are open to keep the screen clear. It remembers your last-used car and reselects it when you return to the menu. It supports 20 languages, including Turkish, and uses its own bitmap font to display special characters correctly. Designed to be lightweight, the panel is only rebuilt when the car, color, language, or speed unit changes. Car statistics are read from each car's `parameters.txt` file, so the mod displays the values defined in those files rather than in-game ratings. Multiplayer has not been tested, and contributions from native speakers to improve translations are always welcome.

### Requirements

This mod needs the **RVGL Lua Modloader**. Download it here: https://www.revoltworld.net/dl/rvgl-lua-modloader/

The panel frame and the car image need the **Custom GUI Utility** script (`mods/custom_gui_utility.lua`). This file is not part of this repository; download it separately.

The panel bitmap font is made from DejaVu Sans Bold. The DejaVu license is permissive and compatible with the MIT License; the license text is in `mods/fonts/DejaVuSans-LICENSE.txt`.

### Installation

1. Find your RVGL game folder. This is the folder that contains `rvgl.exe`.
2. Copy the `mods` folder of this repository into the game folder. If the game folder already has a `mods` folder, merge the two folders.
3. Start the game. The mod loader should now list one more script.

The mod needs these files in its `mods` folder:

- `rvgl_garage.lua` — the mod script
- `images/panel_font.png` — bitmap font of the panel
- `images/panel_icons.png` — panel icons
- `images/spruwire_white.png` — frame image used by `custom_gui_utility.lua`
- `fonts/DejaVuSans-Bold.ttf` — DejaVu Sans Bold font used to make the panel bitmap atlas
- `fonts/DejaVuSans-LICENSE.txt` — DejaVu font license

### Uninstallation

1. Close the game.
2. Delete these files from the game's `mods` folder:
   - `mods/rvgl_garage.lua`
   - `mods/rvgl_garage_car.txt` (saved car record made by the mod)
   - `mods/images/panel_font.png`
   - `mods/images/panel_icons.png`
3. Delete `mods/images/spruwire_white.png`, `mods/fonts/DejaVuSans-Bold.ttf` and `mods/fonts/DejaVuSans-LICENSE.txt` only if no other mod uses them. `mods/custom_gui_utility.lua` does not belong to this repository; you can delete it too if no other mod uses it.
4. Start the game. The panel is gone.
