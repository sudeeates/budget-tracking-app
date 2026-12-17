# Flutter'ı WebSharp backend'ine bağlama

## 1. Dosyaları kopyala
Senin projen `harcama_takip\.vs\flutter_application_1` klasöründe.
Bu zip'teki `flutter_application_1` klasörünü `harcama_takip\.vs\` içine sürükle,
Windows sorunca **"Hedefteki dosyaları değiştir"** de. Değişen dosyalar:

- `pubspec.yaml` (`http` paketi eklendi)
- `lib/` altındaki tüm dosyalar (`lib/services/api_servisi.dart` yeni)
- `android/app/src/main/AndroidManifest.xml` (internet izni ve http izni eklendi)

Sonra o klasörde terminal aç:
```
flutter pub get
```

> Not: `.vs` klasörü Visual Studio'nun kendi gizli klasörü; VS bazen onu silebilir.
> Projeyi `harcama_takip\flutter_application_1` gibi normal bir klasöre taşıman daha güvenli.

## 2. Önce backend'i çalıştır
Visual Studio'da `WebSharp.sln` → F5. Swagger açılıyorsa backend hazır.
(Hem `https://localhost:7000` hem `http://localhost:5000` dinliyor; Flutter `http://localhost:5000` kullanır, sertifika sorunu çıkmaz.)

## 3. Flutter'ı çalıştır
- **Windows masaüstü** veya **Chrome (web)**: ek ayar yok → `flutter run -d windows` veya `flutter run -d chrome`
- **Android emülatör**: adres otomatik `http://10.0.2.2:5000` olur, manifest ayarları zip'te hazır.
- **Gerçek telefon**: telefon ve bilgisayar aynı Wi-Fi'da olmalı. `main()` içine
  `ApiServisi.ozelTabanUrl = 'http://BILGISAYAR_IP:5000';` ekle ve backend'in
  `launchSettings.json` dosyasında `http://localhost:5000` yerine `http://0.0.0.0:5000` yaz.

## Giriş
- `sude.ates` / `123456` (giriş ekranında hazır gelir)
- "Hızlı Demo Girişi" → demo hesap

## Ne değişti?
- Giriş, demo giriş, işlem ekle/düzenle/sil ve bütçe limiti artık backend'e kaydediliyor (uygulamayı kapatıp açınca veriler duruyor).
- Toplamlar, alarm ve kategori grafiği backend'deki `/api/butce/ozet`'ten geliyor (içinde bulunulan ay).
- Arama ve kategori filtresi anında çalışsın diye cihazda yapılıyor.
- Ekranlar aşağı çekilince yenileniyor; sunucu kapalıysa altta hata mesajı çıkıyor.
- Arayüz tasarımı aynı kaldı.
