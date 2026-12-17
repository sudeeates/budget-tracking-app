using Microsoft.AspNetCore.Mvc;
using WebSharp.Api.Data;
using WebSharp.Api.Dtos;
using WebSharp.Api.Services;

namespace WebSharp.Api.Controllers;

/// <summary>Bütçe özeti, alarm seviyesi ve aylık limit.</summary>
[Route("api/butce")]
public class ButceController(AppDbContext db, IButceServisi butce) : ApiControllerBase
{
    /// <summary>
    /// Ana panel kartları ve grafikler için özet: toplam gelir/gider, net bakiye,
    /// limit kullanım oranı, alarm seviyesi ve mesajı, kategori dağılımı.
    /// Yıl/ay verilmezse içinde bulunulan ay hesaplanır.
    /// </summary>
    [HttpGet("ozet")]
    [ProducesResponseType<ButceOzetiDto>(StatusCodes.Status200OK)]
    public async Task<ActionResult<ButceOzetiDto>> Ozet([FromQuery] int? yil, [FromQuery] int? ay)
    {
        var simdi = DateTime.UtcNow;
        var y = yil is >= 2000 and <= 2100 ? yil.Value : simdi.Year;
        var a = ay is >= 1 and <= 12 ? ay.Value : simdi.Month;

        var ozet = await butce.OzetGetirAsync(AktifKullaniciId, y, a);
        return ozet is null ? Unauthorized() : Ok(ozet);
    }

    /// <summary>"Aylık Bütçe Limiti" diyalogu.</summary>
    [HttpPut("limit")]
    [ProducesResponseType<ButceLimitiIstegi>(StatusCodes.Status200OK)]
    public async Task<ActionResult<ButceLimitiIstegi>> LimitGuncelle(ButceLimitiIstegi istek)
    {
        var kullanici = await db.Kullanicilar.FindAsync(AktifKullaniciId);
        if (kullanici is null) return Unauthorized();

        kullanici.AylikButceLimiti = istek.AylikButceLimiti;
        await db.SaveChangesAsync();
        return Ok(new ButceLimitiIstegi(kullanici.AylikButceLimiti));
    }
}
