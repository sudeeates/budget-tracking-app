namespace WebSharp.Api.Models;

/// <summary>Flutter'daki FinansKaydi modelinin veritabanı karşılığı.</summary>
public class FinansKaydi
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public string Baslik { get; set; } = string.Empty;
    public decimal Tutar { get; set; }
    public string Kategori { get; set; } = string.Empty;
    public IslemTipi Tip { get; set; }
    public DateTime Tarih { get; set; } = DateTime.UtcNow;
    public string Not { get; set; } = string.Empty;

    public Guid KullaniciId { get; set; }
    public Kullanici? Kullanici { get; set; }
}
