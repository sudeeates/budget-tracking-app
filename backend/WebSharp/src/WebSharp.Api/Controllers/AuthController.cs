using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using WebSharp.Api.Data;
using WebSharp.Api.Dtos;
using WebSharp.Api.Models;
using WebSharp.Api.Services;

namespace WebSharp.Api.Controllers;

[Route("api/auth")]
public class AuthController(AppDbContext db, ISifreServisi sifre, IJwtServisi jwt) : ApiControllerBase
{
    /// <summary>Giriş ekranındaki "Giriş Yap" butonu. Kullanıcı adı veya e-posta ile giriş.</summary>
    /// <param name="istek">Kimlik bilgileri.</param>
    /// <param name="oturumAcikTut">"Oturumu açık tut" kutusu: true ise token 30 gün geçerli.</param>
    [AllowAnonymous]
    [HttpPost("giris")]
    [ProducesResponseType<GirisYaniti>(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<GirisYaniti>> Giris(GirisIstegi istek, [FromQuery] bool oturumAcikTut = true)
    {
        var anahtar = istek.KullaniciAdiVeyaEposta.Trim().ToLowerInvariant();
        var kullanici = await db.Kullanicilar
            .FirstOrDefaultAsync(k => k.KullaniciAdi == anahtar || k.Eposta == anahtar);

        if (kullanici is null || !sifre.Dogrula(istek.Sifre, kullanici.SifreHash))
            return Unauthorized(new ProblemDetails { Title = "Kullanıcı adı veya şifre hatalı." });

        return Ok(Yanit(kullanici, oturumAcikTut));
    }

    /// <summary>"Hızlı Demo Girişi" butonu. Şifresiz olarak demo hesaba giriş yapar.</summary>
    [AllowAnonymous]
    [HttpPost("demo")]
    [ProducesResponseType<GirisYaniti>(StatusCodes.Status200OK)]
    public async Task<ActionResult<GirisYaniti>> DemoGiris()
    {
        var demo = await db.Kullanicilar.FirstAsync(k => k.KullaniciAdi == SeedData.DemoKullaniciAdi);
        return Ok(Yanit(demo, oturumAcikTut: false));
    }

    /// <summary>Yeni kullanıcı kaydı. Başarılı olursa doğrudan token döner.</summary>
    [AllowAnonymous]
    [HttpPost("kayit")]
    [ProducesResponseType<GirisYaniti>(StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status409Conflict)]
    public async Task<ActionResult<GirisYaniti>> KayitOl(KayitOlIstegi istek)
    {
        var kullaniciAdi = istek.KullaniciAdi.Trim().ToLowerInvariant();
        var eposta = string.IsNullOrWhiteSpace(istek.Eposta) ? null : istek.Eposta.Trim().ToLowerInvariant();

        if (await db.Kullanicilar.AnyAsync(k => k.KullaniciAdi == kullaniciAdi || (eposta != null && k.Eposta == eposta)))
            return Conflict(new ProblemDetails { Title = "Bu kullanıcı adı veya e-posta zaten kayıtlı." });

        var kullanici = new Kullanici
        {
            KullaniciAdi = kullaniciAdi,
            Eposta = eposta,
            AdSoyad = istek.AdSoyad?.Trim() ?? kullaniciAdi,
            SifreHash = sifre.Hashle(istek.Sifre),
        };
        db.Kullanicilar.Add(kullanici);
        await db.SaveChangesAsync();

        return CreatedAtAction(nameof(Ben), null, Yanit(kullanici, oturumAcikTut: true));
    }

    /// <summary>Token sahibi kullanıcının bilgileri (ana paneldeki kullanıcı adı için).</summary>
    [HttpGet("ben")]
    [ProducesResponseType<KullaniciDto>(StatusCodes.Status200OK)]
    public async Task<ActionResult<KullaniciDto>> Ben()
    {
        var k = await db.Kullanicilar.AsNoTracking().FirstOrDefaultAsync(x => x.Id == AktifKullaniciId);
        return k is null ? Unauthorized() : Ok(ToDto(k));
    }

    private GirisYaniti Yanit(Kullanici k, bool oturumAcikTut)
    {
        var (token, bitis) = jwt.TokenUret(k, oturumAcikTut);
        return new GirisYaniti(token, bitis, ToDto(k));
    }

    private static KullaniciDto ToDto(Kullanici k) =>
        new(k.Id, k.KullaniciAdi, k.Eposta, k.AdSoyad, k.AylikButceLimiti);
}
