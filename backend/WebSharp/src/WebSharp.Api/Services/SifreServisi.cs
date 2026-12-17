using System.Security.Cryptography;

namespace WebSharp.Api.Services;

public interface ISifreServisi
{
    string Hashle(string sifre);
    bool Dogrula(string sifre, string hash);
}

/// <summary>PBKDF2 (SHA-256, 100.000 tur) ile şifre saklama. Ek paket gerektirmez.</summary>
public class SifreServisi : ISifreServisi
{
    private const int TuzBoyutu = 16;
    private const int AnahtarBoyutu = 32;
    private const int Tur = 100_000;

    public string Hashle(string sifre)
    {
        var tuz = RandomNumberGenerator.GetBytes(TuzBoyutu);
        var anahtar = Rfc2898DeriveBytes.Pbkdf2(sifre, tuz, Tur, HashAlgorithmName.SHA256, AnahtarBoyutu);
        return $"{Tur}.{Convert.ToBase64String(tuz)}.{Convert.ToBase64String(anahtar)}";
    }

    public bool Dogrula(string sifre, string hash)
    {
        var parcalar = hash.Split('.');
        if (parcalar.Length != 3 || !int.TryParse(parcalar[0], out var tur)) return false;
        var tuz = Convert.FromBase64String(parcalar[1]);
        var beklenen = Convert.FromBase64String(parcalar[2]);
        var gercek = Rfc2898DeriveBytes.Pbkdf2(sifre, tuz, tur, HashAlgorithmName.SHA256, beklenen.Length);
        return CryptographicOperations.FixedTimeEquals(gercek, beklenen);
    }
}
