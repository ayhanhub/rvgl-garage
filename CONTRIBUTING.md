# RVGL Garage'a Katkı

Bu rehber iki dilde yazılmıştır. Türkçe kısım üstte, İngilizce kısım altta.

## TÜRKÇE

RVGL Garage'ı geliştirmeye ilgi gösterdiğin için teşekkürler. Hata bildirimi, çeviri düzeltmesi ve kod değişikliği memnuniyetle karşılanır.

### Hata bildirimi

Bir issue aç ve şunları yaz:

- Ne olmasını bekliyordun, bunun yerine ne oldu.
- Oyun modu (Time Trial veya Practice), araba ve pist.
- RVGL sürümün ve mod loader sürümün.
- `modloader.log` içindeki yeni `[ERROR]` satırları.
- Sorun ekranda görünüyorsa bir ekran görüntüsü.

### Kod değiştirme

1. Bu depoyu fork'la.
2. Değişikliğin için bir dal aç: `git checkout -b degisikligim`.
3. Değişikliğini `mods/rvgl_garage.lua` ya da `mods/` altındaki diğer dosyalarda yap.
4. Ne yaptığını ve neden yaptığını söyleyen kısa bir mesajla commit at.
5. Dalını push'la ve `main` dalına karşı bir pull request aç.

Lütfen her pull request küçük ve tek bir konu hakkında olsun. Oyunda neyi denediğini anlat.

### Kod kuralları

- Mod Time Trial ve Practice'te çalışmalı. Paneli tek yarışta veya çok oyunculuda göstermeyin: orada fazla bilgi hile olarak kullanılabilir.
- Panel duraklatma menüsünün, yükleme ekranının ve geri sayımın üzerine çizilmemeli.
- Bir menü veya yükleme ekranı açıkken ön menüdeki araba değiştirilmemeli.
- Panele yeni yazı eklenirse `mods/rvgl_garage.lua` içindeki `LOCALES` tablosundaki tüm dillere eklenmeli. Eksik çeviri İngilizceye düşer.
- Panel düzen önbelleği korunmalı: düzen yalnızca araba, renk, dil, hız birimi veya bir panel ayarı değişince yeniden kurulur.
- Mevcut bir dosyayı değiştirmek yetiyorsa yeni dosya eklemeyin.

### Çeviriler

Çeviriye yardım etmek için kod yazman gerekmez. `mods/rvgl_garage.lua` içindeki `LOCALES` tablosunda kendi dilinin yazılarını düzelt ve bir pull request aç. Ana dili o dil olan oyuncular özellikle beklenir.

### Lisans

Katkıda bulunarak değişikliklerinin `LICENSE` dosyasındaki MIT Lisansı altında yayınlanmasını kabul etmiş olursun.

## ENGLISH

Thanks for your interest in improving RVGL Garage. Bug reports, translation fixes and code changes are welcome.

### Reporting bugs

Open an issue and tell us:

- What you expected to happen and what happened instead.
- The game mode (Time Trial or Practice), the car and the track.
- Your RVGL version and mod loader version.
- Any new `[ERROR]` lines in `modloader.log`.
- A screenshot if the problem is visible on screen.

### Changing code

1. Fork this repository.
2. Create a branch for your change: `git checkout -b my-change`.
3. Make your change in `mods/rvgl_garage.lua` or the other files under `mods/`.
4. Commit with a short message that says what and why.
5. Push your branch and open a pull request against `main`.

Please keep a pull request small and about one thing. Describe what you tested in the game.

### Code rules

- Keep the mod working in Time Trial and Practice. Do not show the panel in single race or multiplayer: extra information there can be used as a cheat.
- The panel must not draw over the pause menu, the loading screen or the countdown.
- Do not change the frontend car while a menu or the loading screen is open.
- New panel text must be added to all languages in `LOCALES` in `mods/rvgl_garage.lua`. Missing translations fall back to English.
- Keep the panel layout cache: the layout is rebuilt only when the car, color, language, speed unit or a panel setting changes.
- Do not add new files if a change to an existing file is enough.

### Translations

You do not need to write code to help with translations. Edit the texts in `LOCALES` in `mods/rvgl_garage.lua` for your language and open a pull request. Native speakers are especially welcome.

### License

By contributing, you agree that your changes are released under the MIT License in `LICENSE`.
