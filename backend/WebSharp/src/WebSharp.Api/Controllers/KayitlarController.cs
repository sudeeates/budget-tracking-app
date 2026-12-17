using System.Globalization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using WebSharp.Api.Data;
using WebSharp.Api.Dtos;
using WebSharp.Api.Models;

namespace WebSharp.Api.Controllers;

/// <summary>Gelir/gider kayıtları (ButceController: kayitEkle, kayitGuncelle, kayitSil, filtrelenmisKayitlar).</summary>
[Route("api/kayitlar")]
public class KayitlarController(AppDbContext db) : ApiControllerBase
{
    private static readonly CultureInfo Tr = CultureInfo.GetCultureInfo("tr-TR");

    /// <summary>Kayıtları en yeniden eskiye listeler. Kategori ve arama filtresi isteğe bağlıdır.</summary>
    /// <param name="kategori">"Tümü" veya boş bırakılırsa filtre uygulanmaz.</param>
    /// <param name="arama">Başlık, kategori ve notta (büyük/küçük harf duyarsız) arar.</param>
    /// <param name="yil">Verilirse sadece o yılın kayıtları.</param>
    /// <param name="ay">Yıl ile birlikte verilirse sadece o ayın kayıtları.</param>
    [HttpGet]
    public async Task<ActionResult<IEnumerable<FinansKaydiDto>>> Listele(
        [FromQuery] string? kategori, [FromQuery] string? arama, [FromQuery] int? yil, [FromQuery] int? ay)
    {
        var sorgu = db.FinansKayitlari.AsNoTracking().Where(k => k.KullaniciId == AktifKullaniciId);

        if (!string.IsNullOrWhiteSpace(kategori) && kategori != Kategoriler.Tumu)
            sorgu = sorgu.Where(k => k.Kategori == kategori);

        if (yil is >= 2000 and <= 2100)
        {
            var bas = ay is >= 1 and <= 12
                ? new DateTime(yil.Value, ay.Value, 1, 0, 0, 0, DateTimeKind.Utc)
                : new DateTime(yil.Value, 1, 1, 0, 0, 0, DateTimeKind.Utc);
            var son = ay is >= 1 and <= 12 ? bas.AddMonths(1) : bas.AddYears(1);
            sorgu = sorgu.Where(k => k.Tarih >= bas && k.Tarih < son);
        }

        var liste = await sorgu.OrderByDescending(k => k.Tarih).ToListAsync();

        // Türkçe karakterlerde (İ, ı, Ş...) doğru çalışması için arama bellekte yapılır.
        var aranan = arama?.Trim().ToLower(Tr);
        if (!string.IsNullOrEmpty(aranan))
        {
            liste = liste.Where(k =>
                k.Baslik.ToLower(Tr).Contains(aranan) ||
                k.Kategori.ToLower(Tr).Contains(aranan) ||
                k.Not.ToLower(Tr).Contains(aranan)).ToList();
        }

        return Ok(liste.Select(k => k.ToDto()));
    }

    [HttpGet("{id:guid}")]
    [ProducesResponseType<FinansKaydiDto>(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<FinansKaydiDto>> Getir(Guid id)
    {
        var kayit = await db.FinansKayitlari.AsNoTracking()
            .FirstOrDefaultAsync(k => k.Id == id && k.KullaniciId == AktifKullaniciId);
        return kayit is null ? NotFound() : Ok(kayit.ToDto());
    }

    /// <summary>Yeni gelir/gider kaydı ("Kaydet" butonu).</summary>
    [HttpPost]
    [ProducesResponseType<FinansKaydiDto>(StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<ActionResult<FinansKaydiDto>> Ekle(FinansKaydiIstegi istek)
    {
        var hata = Dogrula(istek, out var kategori);
        if (hata is not null) return hata;

        var kayit = new FinansKaydi
        {
            KullaniciId = AktifKullaniciId,
            Baslik = istek.Baslik.Trim(),
            Tutar = istek.Tutar,
            Kategori = kategori,
            Tip = istek.Tip,
            Tarih = istek.Tarih?.ToUniversalTime() ?? DateTime.UtcNow,
            Not = istek.Not?.Trim() ?? string.Empty,
        };
        db.FinansKayitlari.Add(kayit);
        await db.SaveChangesAsync();

        return CreatedAtAction(nameof(Getir), new { id = kayit.Id }, kayit.ToDto());
    }

    /// <summary>Mevcut kaydı günceller ("Güncelle" butonu).</summary>
    [HttpPut("{id:guid}")]
    [ProducesResponseType<FinansKaydiDto>(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<FinansKaydiDto>> Guncelle(Guid id, FinansKaydiIstegi istek)
    {
        var kayit = await db.FinansKayitlari.FirstOrDefaultAsync(k => k.Id == id && k.KullaniciId == AktifKullaniciId);
        if (kayit is null) return NotFound();

        var hata = Dogrula(istek, out var kategori);
        if (hata is not null) return hata;

        kayit.Baslik = istek.Baslik.Trim();
        kayit.Tutar = istek.Tutar;
        kayit.Kategori = kategori;
        kayit.Tip = istek.Tip;
        kayit.Not = istek.Not?.Trim() ?? string.Empty;
        if (istek.Tarih is not null) kayit.Tarih = istek.Tarih.Value.ToUniversalTime();

        await db.SaveChangesAsync();
        return Ok(kayit.ToDto());
    }

    [HttpDelete("{id:guid}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Sil(Guid id)
    {
        var silinen = await db.FinansKayitlari
            .Where(k => k.Id == id && k.KullaniciId == AktifKullaniciId)
            .ExecuteDeleteAsync();
        return silinen == 0 ? NotFound() : NoContent();
    }

    /// <summary>Flutter formundaki kuralı uygular: gelir her zaman "Gelir / Burs", gider ise geçerli bir gider kategorisi.</summary>
    private ActionResult? Dogrula(FinansKaydiIstegi istek, out string kategori)
    {
        kategori = istek.Tip == IslemTipi.Gelir ? Kategoriler.GelirBurs : istek.Kategori;

        if (string.IsNullOrWhiteSpace(istek.Baslik))
            return ValidationProblem(Hata("baslik", "Geçerli bir başlık gir."));
        if (istek.Tip == IslemTipi.Gider && !Kategoriler.GiderKategorileri.Contains(kategori))
            return ValidationProblem(Hata("kategori", $"Geçersiz gider kategorisi: {kategori}"));
        return null;
    }

    private static ValidationProblemDetails Hata(string alan, string mesaj) =>
        new(new Dictionary<string, string[]> { [alan] = new[] { mesaj } });
}
