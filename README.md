# DisableFlagSecure

DisableFlagSecure, Android’de `FLAG_SECURE` kullanan pencerelerin ekran görüntüsünü kendi cihazında alabilmek için geliştirilmiş bir root modülüdür. Kurulum sırasında cihazın kendi `services.jar` dosyasından bir kopya hazırlar. Yeniden başlatıldığında bu kopyayı modül yöneticisi devreye alır. Değişiklik sistem genelinde geçerlidir.

**[v4.1.2 kurulum ZIP’ini indir](https://raw.githubusercontent.com/JrSpatt/disableflagsecure/HEAD/downloads/DisableFlagSecure_v4.1.2.zip)** · [Modül kaynakları](module/) · [Lisans](LICENSE)

## Uyumluluk

| Bileşen | v4.1.2 |
| --- | --- |
| Android | Kurucu Android 12 (API 31) ve üzerini kabul eder. Uyum, ROM’un framework yapısına da bağlıdır. |
| İşlemci | ARM64 ve 32 bit ARM |
| Modül yöneticisi | Paketteki yükleyici Magisk 26 ve üzerini denetler. |
| Sürüm | `v4.1.2` · `versionCode 43` |

## Kurulum

1. Yukarıdaki bağlantıdan **DisableFlagSecure_v4.1.2.zip** dosyasını indir. GitHub’daki **Code → Download ZIP** seçeneği tüm kaynak deposunu indirir.
2. Önceki sürüm etkinse modülü devre dışı bırakıp cihazı yeniden başlat.
3. Magisk’te **Modüller** bölümünden indirdiğin ZIP’i seç. MIUI veya HyperOS algılanırsa kurucu, isteğe bağlı ek yama için altı saniye bekler. Ses açma tuşu ek yamayı etkinleştirir. Ses kısma tuşu veya sürenin dolması kurulumu varsayılan ayarla sürdürür.
4. Kurulum tamamlanınca cihazı yeniden başlat. Sonucu kendi test uygulamanda ekran görüntüsü alarak kontrol edebilirsin.

Kaldırmak için modül yöneticisinden **DisableFlagSecure** modülünü kaldırıp cihazı yeniden başlat.

## Test durumu

Önceki bir `sweet` cihaz testinde kurucu bir kural eşleşmesi bildirdi. KernelSU ve meta-overlayfs kullanılan denemede yeniden başlatma sonrasında sistem özgün framework dosyasını kullanıyordu ve ekran görüntüsü kısıtlaması devam ediyordu. Bu gözlem tek bir kuruluma aittir. v4.1.2 için aynı cihazda yeni bir uçtan uca test kaydı yoktur.

## Depo içeriği

| Yol | İçerik |
| --- | --- |
| [module/](module/) | Yayımlanan modülün açılmış içeriği, kurulum betikleri ve araçlar |
| [module/META-INF/src/](module/META-INF/src/) | JAR paketleme aracının Go kaynak kodu ve Go lisansı |
| [downloads/](downloads/) | Magisk’e verilecek orijinal sürüm ZIP’i |
| [deploy.cmd](deploy.cmd) | Windows üzerinden kaynakları GitHub’a gönderir |

Kurulum ZIP’inin SHA-256 özeti:

```text
84d5237d15e3b94dc80bd5b311f20006df3c2dc713adffae5baf24cef01362e8
```

## GitHub’a yükleme

Git for Windows kurulu bir bilgisayarda proje paketini klasöre çıkart. Proje klasöründe CMD açıp çalıştır:

```bat
deploy.cmd
```

Betik `JrSpatt/disableflagsecure` deposunu geçici bir klasöre klonlar, proje dosyalarını karşılaştırır ve değişiklik varsa varsayılan dala gönderir. İlk commit için Git kullanıcı adı ve e-posta adresi tanımlı olmalıdır. GitHub kimlik doğrulamasını Git yönetir. Dal koruması veya eşzamanlı bir commit gönderimi engellerse Git’in hata mesajı görünür.

## Lisans ve katkılar

Spatt’ın bu projeye ait özgün kodu ve yayın betikleri **GPL-3.0-only** ile lisanslanmıştır. Paket ayrıca Apktool ve Go bileşenleri içerir. [GPLv3 metni](LICENSE) · [Üçüncü taraf bildirimleri](licenses/README.md)
