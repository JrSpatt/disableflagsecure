# Üçüncü taraf bileşenleri

| Bileşen | Paketteki konum | Kaynak ve lisans |
| --- | --- | --- |
| Apktool | `module/META-INF/tools/apktool.jar` | JAR içindeki sürüm kaydı 2.7.0’dır. Apktool, Ryszard Wiśniewski (Brut.all), Connor Tumbleson (iBotPeaches) ve katkıda bulunanların çalışmasıdır. [Upstream v2.7.0](https://github.com/iBotPeaches/Apktool/tree/v2.7.0) · [Apache License 2.0](Apache-2.0.txt) |
| Go çalışma zamanı ve standart kütüphanesi | `module/META-INF/tools/arm/jarpack` ve `arm64/jarpack` | Go Authors. Dağıtımla gelen [Go lisans bildirimi](../module/META-INF/src/Go-LICENSE) korunmuştur. |

Apktool JAR dosyası Android üzerinde çalışacak biçimde DEX olarak paketlenmiştir. İçindeki bağımlılıklar kendi lisanslarına tabidir. JAR içindeki sürüm kaydında derlemeye ait Git commit kimliği boştur.
