using System.ComponentModel.DataAnnotations;
using WebSharp.Api.Models;

namespace WebSharp.Api.Dtos;

public record ButceLimitiIstegi(
    [Range(0.01, 100_000_000, ErrorMessage = "Limit 0'dan büyük olmalı.")] decimal AylikButceLimiti);

public record KategoriGideriDto(string Kategori, decimal Tutar, double Yuzde);

/// <summary>ButceController'daki hesaplanan alanların (getter'ların) tamamı.</summary>
public record ButceOzetiDto(
    int Yil,
    int Ay,
    decimal ToplamGelir,
    decimal ToplamGider,
    decimal NetBakiye,
    decimal AylikButceLimiti,
    double ButceKullanimOrani,
    ButceAlarmSeviyesi AlarmSeviyesi,
    string AlarmMesaji,
    IReadOnlyList<KategoriGideriDto> KategoriGiderleri,
    double TasarrufYuzdesi);
