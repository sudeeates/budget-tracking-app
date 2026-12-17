using System.ComponentModel.DataAnnotations;

namespace WebSharp.Api.Dtos;

public record GirisIstegi(
    [Required(ErrorMessage = "Lütfen kullanıcı adı gir.")] string KullaniciAdiVeyaEposta,
    [Required, MinLength(4, ErrorMessage = "Şifre en az 4 karakter olmalı.")] string Sifre);

public record KayitOlIstegi(
    [Required, MinLength(3), MaxLength(50)] string KullaniciAdi,
    [Required, MinLength(4, ErrorMessage = "Şifre en az 4 karakter olmalı.")] string Sifre,
    [EmailAddress] string? Eposta,
    [MaxLength(100)] string? AdSoyad);

public record GirisYaniti(string Token, DateTime GecerlilikBitis, KullaniciDto Kullanici);

public record KullaniciDto(Guid Id, string KullaniciAdi, string? Eposta, string AdSoyad, decimal AylikButceLimiti);
