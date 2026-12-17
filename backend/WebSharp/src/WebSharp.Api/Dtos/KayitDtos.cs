using System.ComponentModel.DataAnnotations;
using WebSharp.Api.Models;

namespace WebSharp.Api.Dtos;

/// <summary>Flutter'daki FinansKaydi ile aynı alan adları (camelCase JSON).</summary>
public record FinansKaydiDto(
    Guid Id,
    string Baslik,
    decimal Tutar,
    string Kategori,
    IslemTipi Tip,
    DateTime Tarih,
    string Not);

/// <summary>Yeni kayıt ve güncelleme için kullanılan gövde.</summary>
public record FinansKaydiIstegi(
    [Required(ErrorMessage = "Başlık zorunludur."), MaxLength(150)] string Baslik,
    [Range(0.01, 100_000_000, ErrorMessage = "Tutar 0'dan büyük olmalı.")] decimal Tutar,
    [Required] string Kategori,
    IslemTipi Tip,
    [MaxLength(500)] string? Not,
    DateTime? Tarih);

public static class KayitMapping
{
    public static FinansKaydiDto ToDto(this FinansKaydi k) =>
        new(k.Id, k.Baslik, k.Tutar, k.Kategori, k.Tip, DateTime.SpecifyKind(k.Tarih, DateTimeKind.Utc), k.Not);
}
