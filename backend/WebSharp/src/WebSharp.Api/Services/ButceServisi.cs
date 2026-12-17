using Microsoft.EntityFrameworkCore;
using WebSharp.Api.Data;
using WebSharp.Api.Dtos;
using WebSharp.Api.Models;

namespace WebSharp.Api.Services;

public interface IButceServisi
{
    Task<ButceOzetiDto?> OzetGetirAsync(Guid kullaniciId, int yil, int ay);
}

/// <summary>ButceController (Flutter) içindeki hesaplamaların sunucu tarafı karşılığı.</summary>
public class ButceServisi(AppDbContext db) : IButceServisi
{
    public async Task<ButceOzetiDto?> OzetGetirAsync(Guid kullaniciId, int yil, int ay)
    {
        var kullanici = await db.Kullanicilar.AsNoTracking().FirstOrDefaultAsync(k => k.Id == kullaniciId);
        if (kullanici is null) return null;

        var baslangic = new DateTime(yil, ay, 1, 0, 0, 0, DateTimeKind.Utc);
        var bitis = baslangic.AddMonths(1);

        var kayitlar = await db.FinansKayitlari.AsNoTracking()
            .Where(k => k.KullaniciId == kullaniciId && k.Tarih >= baslangic && k.Tarih < bitis)
            .Select(k => new { k.Tip, k.Tutar, k.Kategori })
            .ToListAsync();

        var toplamGelir = kayitlar.Where(k => k.Tip == IslemTipi.Gelir).Sum(k => k.Tutar);
        var toplamGider = kayitlar.Where(k => k.Tip == IslemTipi.Gider).Sum(k => k.Tutar);
        var net = toplamGelir - toplamGider;
        var limit = kullanici.AylikButceLimiti;

        var oran = limit <= 0 ? 0.0 : (double)(toplamGider / limit);
        var seviye = oran >= 1.0 ? ButceAlarmSeviyesi.Kritik
                   : oran >= 0.8 ? ButceAlarmSeviyesi.Uyari
                   : ButceAlarmSeviyesi.Guvenli;

        var yuzde = Math.Round(oran * 100).ToString("0");
        var mesaj = seviye switch
        {
            ButceAlarmSeviyesi.Kritik => $"Kritik Alarm (%{yuzde}) — Aylık gider limiti aşıldı.",
            ButceAlarmSeviyesi.Uyari => $"Uyarı Seviyesi (%{yuzde}) — Bütçe limitine yaklaşılıyor.",
            _ => $"Güvenli Durum (%{yuzde}) — Bütçe planı dahilinde.",
        };

        var kategoriGiderleri = kayitlar
            .Where(k => k.Tip == IslemTipi.Gider)
            .GroupBy(k => k.Kategori)
            .Select(g => new { Kategori = g.Key, Tutar = g.Sum(x => x.Tutar) })
            .OrderByDescending(x => x.Tutar)
            .Select(x => new KategoriGideriDto(
                x.Kategori,
                x.Tutar,
                toplamGider > 0 ? Math.Round((double)(x.Tutar / toplamGider) * 100, 1) : 0))
            .ToList();

        var tasarruf = toplamGelir > 0
            ? Math.Clamp((double)(net / toplamGelir) * 100, -100.0, 100.0)
            : 0.0;

        return new ButceOzetiDto(
            yil, ay, toplamGelir, toplamGider, net, limit,
            Math.Round(oran, 4), seviye, mesaj, kategoriGiderleri, Math.Round(tasarruf, 1));
    }
}
