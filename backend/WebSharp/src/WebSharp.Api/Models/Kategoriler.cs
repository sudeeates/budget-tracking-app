namespace WebSharp.Api.Models;

/// <summary>ButceController.kategoriler listesi ile aynı sabit kategoriler.</summary>
public static class Kategoriler
{
    public const string Tumu = "Tümü";
    public const string GelirBurs = "Gelir / Burs";

    public static readonly IReadOnlyList<string> Hepsi = new[]
    {
        Tumu,
        "Kira & Fatura",
        "Mutfak & Gıda",
        "Ulaşım",
        "Eğitim",
        "Eğlence",
        GelirBurs,
    };

    /// <summary>Gider kaydında seçilebilen kategoriler ("Tümü" ve "Gelir / Burs" hariç).</summary>
    public static IEnumerable<string> GiderKategorileri =>
        Hepsi.Where(k => k != Tumu && k != GelirBurs);
}
