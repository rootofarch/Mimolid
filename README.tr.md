<p align="center"><img src="docs/hero-tr.webp" alt="Mimolid: MacBook'un için Mac mini tarzı mod. Kapak kapalı, ekran yok, ağdan hâlâ erişilebilir."></p>
<h1 align="center">Mimolid</h1>
<p align="center">MacBook'un için Mac mini tarzı mod: kapak kapalı, ekran yok, ağdan hâlâ erişilebilir.</p>
<p align="center"><a href="https://github.com/rootofarch/Mimolid/releases/latest/download/Mimolid-arm64.zip"><b>Apple silicon için indir</b></a> · <a href="https://github.com/rootofarch/Mimolid/releases/latest/download/Mimolid.zip">Intel veya evrensel</a> · <a href="https://rootofarch.github.io/Mimolid/">Web sitesi</a> · <a href="README.md">English</a></p>

## Ne işe yarar?

MacBook'un kapağını kapatınca Mac uyur ve çalışan işler durur. Mimolid'i açarsan Mac kapağı kapalı çalışmaya devam eder. Varsayılan olarak bu yalnızca şarjdayken olur. Uzun süren derlemeler, yapay zekâ ajanları, indirmeler veya ekransız bir ev sunucusu için kullanabilirsin.

Adı **mi**ni **mo**de ve **lid** (kapak) kelimelerinden gelir.

Mod yalnızca sen açınca devreye girer. Kapalıyken Mac'in uyku davranışı değişmez, yani kapağı kapattığında pil harcamaz.

## Kullanım

Uygulama menü çubuğunda durur.

<p align="center"><img src="docs/menu-tr.webp" width="290" alt="1 ile 30 gün arası süreleri gösteren Mimolid menüsü"></p>

<p align="center"><sub>Bu sayfadaki menü görselleri, uygulamanın kendi metinlerinden çizilmiş temsili görsellerdir. Gerçek menüler macOS görünümündedir.</sub></p>

| İşlem | Sonuç |
| --- | --- |
| Sağ tık | Süresiz açar, açıksa kapatır |
| Sol tık | Menüyü açar: 1, 2, 3, 5, 7, 14, 30 gün, başka bir süre veya süresiz |

Simgenin yanındaki yazı kalan süreyi gösterir: `3g` üç gün, `5s` beş saat, `∞` süresiz. **Sıcaklığı menü çubuğunda göster** açıksa yanında çip sıcaklığı da görünür.

Mod şu durumlarda kendiliğinden kapanır:

- Seçtiğin süre dolunca
- Mac bir dakikadan uzun süre şarjdan ayrı kalınca (**Yalnızca şarjdayken** açıksa)
- Pil seçtiğin sınıra inince (**Yalnızca şarjdayken** kapalıysa)

O sırada kapak kapalıysa ve harici ekran bağlı değilse Mac uyur.

## Ayarlar

<p align="center"><img src="docs/settings-tr.webp" width="660" alt="Şarj, pil ve ısı seçeneklerini gösteren Ayarlar menüsü"></p>

| Ayar | Ne yapar | Varsayılan |
| --- | --- | --- |
| Yalnızca şarjdayken | Şarjdan çekince modu kapatır. Pille de çalışsın istersen bunu kapat. | Açık |
| Düşük pil sınırı | Pille çalışırken %5, %10, %20, %30 veya %50'de modu kapatır. | %20 |
| Isınınca duraklat | macOS yüksek veya kritik ısı bildirince Mac'in uyumasına izin verir. | Yalnızca kritik ısıda |
| Sıcaklığı menü çubuğunda göster | Çip sıcaklığını simgenin yanında gösterir, mod kapalıyken de. Menüde her zaman görünür. | Kapalı |

Isı duraklatması: yüksek ısının bir dakika sürmesi gerekir, kritik ısıda hemen duraklar. Kapak kapalıysa Mac uyur ve genellikle sen açana kadar uykuda kalır. Mac uyanık ve soğumuş olunca mod devam eder. Ağır işler normal kullanımda da yüksek ısıya ulaşabilir, bu yüzden **Yüksek ısıda** seçeneğini kesintiyi göze alıyorsan seç.

Sıcaklık: çipin kendi sensörlerinin ortalamasıdır, 15 saniyede bir yenilenir ve okumak için yönetici izni gerekmez. macOS bu sensörler için herkese açık bir API sunmaz, bu yüzden bir macOS güncellemesi bunu bozabilir. Sensörler okunamazsa, örneğin Intel Mac'lerde, sıcaklık gösterilmez. Isı duraklatması buna bağlı değildir.

## Diğer cihazlardan erişim

<p align="center"><img src="docs/access-tr.webp" width="610" alt="SSH, ekran ve dosya paylaşmayı gösteren erişim menüsü"></p>

Mod açıkken Mac tamamen uyanık kalır. Bu yüzden paylaştığın her şey kapak kapalıyken de yerel ağda cevap vermeye devam eder:

- **Uzaktan oturum açma (SSH):** herhangi bir bilgisayardan
- **Ekran paylaşma:** başka bir Mac'ten veya VNC istemcisinden
- **Dosya paylaşma:** Mac, iPhone, iPad ve PC'den
- **Kendi servislerin:** web sunucusu, n8n veya model sunucusu gibi. Yalnızca `localhost`'u değil, ağı dinliyor olmaları gerekir.

Menüdeki **Diğer cihazlardan erişim** bölümünü aç. **Uzaktan oturum açma (SSH)**, **Ekran paylaşma** veya **Dosya paylaşma**'ya tıklayınca Sistem Ayarları'nda o servisin bölümü açılır, oradan açıp kapatabilir ve kimlerin erişebileceğini seçebilirsin. Altlarındaki satırlar adresi kopyalar, örneğin `ssh sen@mac-adin.local`. Adres yalnızca o servis açıkken çalışır.

Uygulamanın yapmadıkları:

- Paylaşımı senin yerine açmaz. Neyi paylaşacağını Sistem Ayarları > Genel > Paylaşma'dan sen seçersin.
- Mac'ini internete açmaz. Ev dışından bağlanmak için Tailscale gibi bir VPN kullan.
- Wi-Fi koparsa, ağ cihazların birbirini görmesini engelliyorsa veya güvenlik duvarı servisi kapatıyorsa erişim olmaz.
- Yeniden başlatmadan sonra uygulamaların ve Mimolid'in açılması için Mac'te bir kez oturum açman gerekir.

## İsteğe bağlı: ekranını başka bir Mac'ten kullan

Mimolid bu adım olmadan da çalışır. Daha verimli kullanmak istersen kur: kapağı kapalı MacBook'u, ekransız bir Mac mini gibi başka bir Mac'ten görüp kontrol edebilirsin.

**Kapağı kapalı duracak MacBook'ta (bir kez)**

1. Sistem Ayarları > Genel > Paylaşma'yı aç.
2. **Ekran Paylaşma**'yı aç. **Uzaktan Yönetim** açıksa önce onu kapat, ikisi birlikte çalışmaz.
3. Yanındaki ⓘ simgesinden kullanıcına izin verildiğini kontrol et.

**Bağlanacağın Mac'te**

1. İki Mac'in aynı ağda ve Mimolid'in açık olduğundan emin ol.
2. Kapağı kapatmadan önce, o MacBook'taki Mimolid menüsünde **Diğer cihazlardan erişim** bölümünü aç ve `vnc://` ile başlayan adresi kopyala.
3. Finder'da Cmd + K'ye bas, adresi yaz (`vnc://mac-adin.local`) ve o Mac'in kullanıcı adı ve parolasıyla gir.

İpuçları:

- İki Mac de Apple silicon ve macOS 14 veya üzeriyse, daha akıcı görüntü için bağlanırken **Yüksek Performans**'ı seç.
- Kapak kapalıyken siyah ekran görürsen Yüksek Performans'ı dene, kapağı aralık bırak veya HDMI dummy plug tak.
- Ev dışından bağlanmak için iki Mac'e de Tailscale gibi bir VPN kur ve onun verdiği adresi kullan. Ekran Paylaşma'yı doğrudan internete açma.

## Diller

Uygulama sistem dilini kullanır: İngilizce, Türkçe, Almanca, Fransızca ve İspanyolca. Diğer dillerde İngilizce açılır.

Yeni dil eklemek için `Resources/en.lproj` klasörünü kopyala, metinleri çevir ve dili `Info.plist` içindeki `CFBundleLocalizations` listesine ekle.

## Kurulum

macOS 13 veya üzeri gerekir. **Kullanmak için derlemen gerekmez.**

1. Uygulamayı indir ve zip'i aç:
   - Apple silicon (M1 ve sonrası): [Mimolid-arm64.zip](https://github.com/rootofarch/Mimolid/releases/latest/download/Mimolid-arm64.zip)
   - Intel veya emin değilsen: [Mimolid.zip](https://github.com/rootofarch/Mimolid/releases/latest/download/Mimolid.zip), ikisinde de çalışır
2. `Mimolid.app` dosyasını Uygulamalar klasörüne taşı ve aç.
3. macOS ilk açılışı engeller. [macOS uygulamayı engellerse](#macos-uygulamayı-engellerse) bölümündeki gibi bir kez izin ver.
4. Modu ilk açışında bir kez onay ver. Mac'inde `sudo` için Touch ID açıksa parmak izin yeter, değilse parolan istenir. Sonraki açışlarda hiçbir şey sorulmaz. Nedeni [İzinler](#izinler) bölümünde.

Her oturumda gelsin istersen menüden **Oturum açılınca başlat**'ı işaretle.

### macOS uygulamayı engellerse

> Apple could not verify “Mimolid” is free of malware that may harm your Mac or compromise your privacy.

Bu uyarı, Apple'ın uygulamayı incelemediğini söyler, zararlı yazılım bulunduğunu değil. Mimolid Apple onaylı (notarized) değil, çünkü bu onay ücretli bir Apple geliştirici üyeliği gerektiriyor.

1. Uyarıda **Bitti**'ye (Done) bas. Çöp Sepeti'ne taşıma seçeneğine (Move to Trash) basma.
2. **Sistem Ayarları > Gizlilik ve Güvenlik**'i aç ve en alta in.
3. Mimolid ile ilgili mesajın yanındaki **Yine de Aç**'a (Open Anyway) bas, sonra parolan veya parmak izinle onayla.

Düğmeyi görmüyorsan uygulamayı tekrar açmayı dene ve ayarlara geri dön. Bunu indirdiğin her sürüm için bir kez yaparsın. İzin vermek istemiyorsan [uygulamayı kendin derle](#kaynaktan-derleme).

## Kaynaktan derleme

Kodu değiştirmek istiyorsan veya hazır dosyayı kullanmak istemiyorsan derleyebilirsin. Xcode gerekmez, Apple'ın Komut Satırı Araçları yeterlidir.

```bash
xcode-select --install   # araçlar yoksa
git clone https://github.com/rootofarch/Mimolid.git
cd Mimolid
./build.sh
open "build/Mimolid.app"
```

Betik, Apple silicon ve Intel için tek bir uygulama üretir. Kendi derlediğin uygulamada "Yine de Aç" adımı gerekmez.

## Nasıl çalışır?

- Mod açılınca `pmset -a disablesleep 1`, kapanınca `pmset -a disablesleep 0` çalışır.
- Mod açıkken güç kaynağı, pil, ısı ve kalan süre 15 saniyede bir kontrol edilir.
- Uygulama çökerse küçük bir bekçi süreç uyku ayarını normale döndürür.
- Uygulamanın kendisi internete bağlanmaz ve veri toplamaz.

| Dosya | İçerik |
| --- | --- |
| `Sources/main.swift` | Uygulamanın tamamı |
| `Resources/` | Simge, çeviriler ve `Info.plist` |
| `docs/` | Web sitesi, README görselleri ve onları çizen betik |
| `build.sh` | Derleme ve paketleme |
| `.github/workflows/build.yml` | GitHub'da otomatik derleme ve sürüm yayınlama |

## İzinler

`disablesleep` ayarını değiştirmek yönetici yetkisi ister. Uygulama, parolanı her seferinde sormamak için `/etc/sudoers.d/mimolid-<kullanıcı no>` dosyasını ekler. Bu dosya yalnızca şu iki komuta parolasız izin verir:

```
/usr/bin/pmset -a disablesleep 1
/usr/bin/pmset -a disablesleep 0
```

Parolanı veya parmak izini macOS'in kendi penceresi sorar, uygulama görmez.

İlk izinde parola yerine Touch ID kullanmak istersen önce `sudo` için Touch ID'yi aç (macOS 14 ve üzeri):

```bash
sed "s/^#auth/auth/" /etc/pam.d/sudo_local.template | sudo tee /etc/pam.d/sudo_local
```

Bu ayar uygulamaya özel değildir, Terminal'deki bütün `sudo` komutları için geçerli olur. Dosya zaten varsa üzerine yazar.

## Kaldırma

**Oturum açılınca başlat** işaretini kaldır, uygulamadan çık, uygulamayı sil ve Terminal'de şunu çalıştır:

```bash
sudo pmset -a disablesleep 0
sudo rm /etc/sudoers.d/mimolid-$(id -u)
```

## Dikkat

- Mod açıkken Mac'i çantaya koyma. Kapağı kapalı çalışan Mac'in havalanması gerekir.
- Mac beklenmedik şekilde kapanırsa uyku ayarı açık kalabilir. Uygulamayı bir kez açmak durumu düzeltir.

## Katkı

Hata bildirimi ve pull request'lere açık. Hata bildirirken macOS sürümünü ve Mac modelini yaz.

Yeni sürüm yayınlamak için `Resources/Info.plist` içindeki sürümü artır ve `v1.1.1` gibi bir etiket gönder. GitHub Actions derleyip Releases sayfasına ekler.

## Lisans

[MIT](LICENSE). Bu proje Apple ile bağlantılı değildir. Mac, Mac mini, iPhone, iPad ve MacBook, Apple Inc.'in ticari markalarıdır.
