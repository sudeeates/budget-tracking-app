using Microsoft.EntityFrameworkCore;
using WebSharp.Api.Models;
using WebSharp.Api.Services;

namespace WebSharp.Api.Data;

/// <summary>
/// Flutter'daki giriş ekranında hazır gelen kullanıcı (sude.ates / 123456) ve
/// "Hızlı Demo Girişi" hesabı, ButceController'daki örnek kayıtlarla oluşturulur.
/// </summary>
public static class SeedData
{
    public const string DemoKullaniciAdi = "demo";

    public static async Task CalistirAsync(AppDbContext db, ISifreServisi sifre)
    {
        await KullaniciOlusturAsync(db, sifre, "sude.ates", "123456", "Sude Ateş", "sude.ates@example.com");
        await KullaniciOlusturAsync(db, sifre, DemoKullaniciAdi, Guid.NewGuid().ToString("N"), "Demo Hesap", null);
        await db.SaveChangesAsync();
    }

    private static async Task KullaniciOlusturAsync(
        AppDbContext db, ISifreServisi sifre, string kullaniciAdi, string parola, string adSoyad, string? eposta)
    {
        if (await db.Kullanicilar.AnyAsync(k => k.KullaniciAdi == kullaniciAdi)) return;

        var kullanici = new Kullanici
        {
            KullaniciAdi = kullaniciAdi,
            AdSoyad = adSoyad,
            Eposta = eposta,
            SifreHash = sifre.Hashle(parola),
            AylikButceLimiti = 5000m,
        };
        kullanici.Kayitlar.AddRange(OrnekKayitlar());
        db.Kullanicilar.Add(kullanici);
    }

    public static IEnumerable<FinansKaydi> OrnekKayitlar()
    {
        var simdi = DateTime.UtcNow;
        return new[]
        {
            new FinansKaydi { Baslik = "Aylık Burs / Gelir", Tutar = 9500m, Kategori = "Gelir / Burs", Tip = IslemTipi.Gelir, Tarih = simdi.AddDays(-4), Not = "Aylık düzenli gelir" },
            new FinansKaydi { Baslik = "Kira & Fatura Payı", Tutar = 1850m, Kategori = "Kira & Fatura", Tip = IslemTipi.Gider, Tarih = simdi.AddDays(-3), Not = "Sabit aylık gider" },
            new FinansKaydi { Baslik = "Market & Kahve", Tutar = 1240m, Kategori = "Mutfak & Gıda", Tip = IslemTipi.Gider, Tarih = simdi.AddDays(-2), Not = "Haftalık gıda ve içecek" },
            new FinansKaydi { Baslik = "T4 Tramvay & Ulaşım", Tutar = 620m, Kategori = "Ulaşım", Tip = IslemTipi.Gider, Tarih = simdi.AddDays(-1), Not = "Kampüs ulaşımı" },
            new FinansKaydi { Baslik = "Ders Notu & Kaynak", Tutar = 450m, Kategori = "Eğitim", Tip = IslemTipi.Gider, Tarih = simdi, Not = "Sunum ve ders materyali" },
        };
    }
}
