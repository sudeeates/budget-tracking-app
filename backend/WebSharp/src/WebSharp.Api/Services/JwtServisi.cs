using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.Tokens;
using WebSharp.Api.Models;

namespace WebSharp.Api.Services;

public class JwtAyarlari
{
    public string Issuer { get; set; } = "WebSharp.Api";
    public string Audience { get; set; } = "WebSharp.Flutter";
    public string Key { get; set; } = string.Empty;
    /// <summary>"Oturumu açık tut" seçilmezse token süresi (dakika).</summary>
    public int KisaSureDakika { get; set; } = 120;
    /// <summary>"Oturumu açık tut" seçilirse token süresi (gün).</summary>
    public int UzunSureGun { get; set; } = 30;
}

public interface IJwtServisi
{
    (string Token, DateTime Bitis) TokenUret(Kullanici kullanici, bool oturumAcikTut);
}

public class JwtServisi(IOptions<JwtAyarlari> ayarlar) : IJwtServisi
{
    private readonly JwtAyarlari _ayar = ayarlar.Value;

    public (string Token, DateTime Bitis) TokenUret(Kullanici kullanici, bool oturumAcikTut)
    {
        var bitis = oturumAcikTut
            ? DateTime.UtcNow.AddDays(_ayar.UzunSureGun)
            : DateTime.UtcNow.AddMinutes(_ayar.KisaSureDakika);

        var claims = new[]
        {
            new Claim(JwtRegisteredClaimNames.Sub, kullanici.Id.ToString()),
            new Claim(JwtRegisteredClaimNames.UniqueName, kullanici.KullaniciAdi),
            new Claim(ClaimTypes.Name, kullanici.KullaniciAdi),
            new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString()),
        };

        var anahtar = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_ayar.Key));
        var token = new JwtSecurityToken(
            issuer: _ayar.Issuer,
            audience: _ayar.Audience,
            claims: claims,
            expires: bitis,
            signingCredentials: new SigningCredentials(anahtar, SecurityAlgorithms.HmacSha256));

        return (new JwtSecurityTokenHandler().WriteToken(token), bitis);
    }
}
