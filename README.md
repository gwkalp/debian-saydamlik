# debian-saydamlik

Temiz bir Debian (GNOME) kurulumundan sonra Zen Browser, Ghostty ve Nautilus (Dosyalar) için saydamlık ayarlarını tek komutla geri getirir.

## Kullanım

```bash
git clone https://github.com/gwkalp/debian-saydamlik.git
cd debian-saydamlik
./saydamlik.sh
```

Script birden fazla kez çalıştırılabilir. Var olan ayarları günceller ve aynı satırı ikinci kez eklemez. Değiştirdiği dosya farklıysa önce `.yedek-TARİH` uzantılı bir yedeğini alır.

Saydamlık oranları isteğe göre değiştirilebilir:

```bash
GHOSTTY_OPACITY=0.85 NAUTILUS_OPACITY=0.68 ./saydamlik.sh
```

## Neler yapılıyor

| Uygulama | Ne değişiyor |
| --- | --- |
| **Zen** | `user.js` dosyasına Linux şeffaflığı açılıyor (`zen.widget.linux.transparency`). Arka plana geçen pencerenin griye boyanması kapatılıyor. `userChrome.css` ve `userContent.css` dosyaları yükleniyor ve web sayfalarının arka planı saydam yapılıyor. Menüler, pop-up'lar ve form alanları okunabilirlik için düz renkte kalıyor. Taskbar tab (web uygulaması) pencereleri de saydam yapılıyor. Siteler karanlık temaya zorlanıyor ve Zen kurulum klasörüne `distribution/policies.json` konarak Dark Reader eklentisi otomatik kuruluyor; koyu yazılar açık renge dönüyor, saydam arka plan korunuyor. |
| **Ghostty** | Ayar dosyası yoksa tema dahil tüm ayarlar (`ghostty/config`) kuruluyor. Ayar dosyası varsa sadece `background-opacity` değeri güncelleniyor. |
| **Nautilus** | `~/.config/gtk-4.0/gtk.css` dosyasına işaretli bir blok ekleniyor. Pencere zemini yarı saydam oluyor. |

## Sıfır kurulumda sıra

1. Zen'i kur, **bir kez açıp kapat** (profil klasörü bu sırada oluşur).
2. `./saydamlik.sh` komutunu çalıştır.
3. Zen'de çalışma alanı rengini seçtiğin yerdeki **saydamlık (opacity) kaydırıcısını** yaklaşık 0.68'e çek. Bu değer Zen'in oturum dosyasında tutuluyor, script bunu ayarlayamıyor.
4. Zen'i ve Dosyalar'ı yeniden başlat (`nautilus -q`).

## Geri almak

- Zen: profil klasöründeki `chrome/userContent.css` ve `chrome/userChrome.css` dosyalarını sil, `user.js` dosyasından ilgili satırları çıkar.
- Dark Reader: Zen kurulum klasöründeki `distribution/policies.json` dosyasını sil, eklentiyi Zen içinden kaldır.
- Nautilus: `gtk.css` dosyasındaki `debian-saydamlik nautilus` bloğunu sil.
- Ghostty: `background-opacity = 1` yap.
