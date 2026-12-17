# WebSharp API — Akıllı Harcama & Bütçe Takip (Backend)

Flutter uygulamasının (`websharp`) C# / ASP.NET Core backend'i.

## Teknoloji
- **.NET 8 (LTS)**, ASP.NET Core Web API (Controller tabanlı)
- **Entity Framework Core 8 + SQLite** (kurulum gerektirmez, ilk çalıştırmada `websharp.db` oluşur)
- **JWT** ile kimlik doğrulama, şifreler PBKDF2-SHA256 ile saklanır
- **Swagger** arayüzü: http://localhost:5000/swagger

## Visual Studio'da çalıştırma
1. `WebSharp.sln` dosyasını **Visual Studio 2022** (17.8 veya üstü) ile aç (ASP.NET ve web geliştirme iş yükü kurulu olmalı).
2. Başlangıç profili olarak **http** seç ve **F5**'e bas.
3. Tarayıcıda Swagger açılır. Veritabanı ve örnek veriler otomatik oluşur.

Komut satırından: `dotnet run --project src/WebSharp.Api --launch-profile http`

## Hazır hesaplar
| Kullanıcı | Şifre | Not |
|---|---|---|
| `sude.ates` | `123456` | Giriş ekranındaki varsayılan bilgiler |
| `demo` | — | `POST /api/auth/demo` ("Hızlı Demo Girişi") |

İkisi de Flutter'daki 5 örnek kayıtla ve 5000 ₺ limitle başlar.

## Uç noktalar
| Metot | Yol | Flutter karşılığı |
|---|---|---|
| POST | `/api/auth/giris?oturumAcikTut=true` | Giriş Yap |
| POST | `/api/auth/demo` | Hızlı Demo Girişi |
| POST | `/api/auth/kayit` | (yeni kullanıcı kaydı) |
| GET | `/api/auth/ben` | aktif kullanıcı bilgisi |
| GET | `/api/kategoriler` | `kategoriler` |
| GET | `/api/kategoriler/gider` | form açılır listesi |
| GET | `/api/kayitlar?kategori=&arama=&yil=&ay=` | `filtrelenmisKayitlar` |
| GET | `/api/kayitlar/{id}` | tek kayıt |
| POST | `/api/kayitlar` | `kayitEkle` |
| PUT | `/api/kayitlar/{id}` | `kayitGuncelle` |
| DELETE | `/api/kayitlar/{id}` | `kayitSil` |
| GET | `/api/butce/ozet?yil=&ay=` | toplamGelir, toplamGider, netBakiye, butceKullanimOrani, alarmSeviyesi, alarmMesaji, kategoriGiderleri |
| PUT | `/api/butce/limit` | `butceLimitiGuncelle` |

`/api/auth/*` (demo/giris/kayit) ve `/api/kategoriler` dışındaki tüm uç noktalar `Authorization: Bearer <token>` ister.

### Örnek kayıt gövdesi
```json
{ "baslik": "Market", "tutar": 250, "kategori": "Mutfak & Gıda", "tip": "gider", "not": "haftalık" }
```
`tip` değeri `"gider"` veya `"gelir"`. Gelir kayıtlarında kategori her zaman `"Gelir / Burs"` olarak kaydedilir (Flutter formundaki kural).

### Bütçe özeti
Yıl/ay verilmezse **içinde bulunulan ay** hesaplanır ("Aylık bütçe limiti" mantığı). Alarm eşikleri Flutter ile aynı: %80 ve üzeri `uyari`, %100 ve üzeri `kritik`.

## Flutter bağlantısı
`flutter_entegrasyon/api_servisi.dart` dosyasını `lib/services/` altına kopyala ve `pubspec.yaml`'a `http: ^1.2.0` ekle.
- Android emülatör: `http://10.0.2.2:5000`
- Web / Windows / iOS simülatör: `http://localhost:5000`

## Ayarlar (`appsettings.json`)
- `Jwt:Key` → **yayına almadan önce değiştir** (en az 32 karakter).
- `ConnectionStrings:Varsayilan` → SQLite dosya yolu.
- `Cors:IzinliKaynaklar` → varsayılan `*`; yayında kendi alan adınla sınırla.

### SQL Server'a geçmek istersen
1. `Microsoft.EntityFrameworkCore.SqlServer` paketini ekle, `Program.cs`'de `UseSqlite` yerine `UseSqlServer` yaz.
2. Bağlantı cümlesi: `Server=(localdb)\\MSSQLLocalDB;Database=WebSharp;Trusted_Connection=True;TrustServerCertificate=True`
3. `Data/Migrations` klasörünü sil, Package Manager Console'da: `Add-Migration IlkKurulum -OutputDir Data/Migrations`.

## Proje yapısı
```
src/WebSharp.Api
├── Controllers   AuthController, KayitlarController, ButceController, KategorilerController
├── Data          AppDbContext, SeedData, Migrations
├── Dtos          istek/yanıt modelleri
├── Models        Kullanici, FinansKaydi, enum'lar, Kategoriler
├── Services      JwtServisi, SifreServisi, ButceServisi
└── Program.cs
```
