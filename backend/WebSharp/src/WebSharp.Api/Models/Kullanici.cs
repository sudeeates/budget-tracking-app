namespace WebSharp.Api.Models;

public class Kullanici
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public string KullaniciAdi { get; set; } = string.Empty;
    public string? Eposta { get; set; }
    public string AdSoyad { get; set; } = string.Empty;
    public string SifreHash { get; set; } = string.Empty;

    /// <summary>Aylık gider limiti (₺). Flutter'daki varsayılan 5000.</summary>
    public decimal AylikButceLimiti { get; set; } = 5000m;

    public DateTime OlusturmaTarihi { get; set; } = DateTime.UtcNow;

    public List<FinansKaydi> Kayitlar { get; set; } = new();
}
