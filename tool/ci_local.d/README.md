# tool/ci_local.d — yerel CI kanca noktası

`tool/ci_local.sh` kapılardan sonra, ağır adımlardan (tam test, APK, AAB) önce bu dizindeki `*.sh` dosyalarını ada göre sırayla koşar.

- Ortam: `CI_LOCAL_ROOT` (depo kökü), `CI_LOCAL_OUT` (kayıt dizini; ek çıktı buraya yazılabilir).
- Sıfır dışı çıkış kodu = `hooks` adımı düşer, yerel CI `FAIL` olur.
- Betik yalnız okuma yapmalı; depoyu değiştirmemeli, ağ kullanmamalı.
- **LIFE-090a (Y4/Y5/Y11 otomatik denetimi)** için ayrılmış yerdir: kural denetimi `tool/ci_local.d/90-y-kurallari.sh` olarak eklenir. Aynı betik CI'a `architecture.yml` içinden de bağlanabilir.
- Kanca yoksa adım "kanca yok" yazıp geçer.
