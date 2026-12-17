using Microsoft.EntityFrameworkCore;
using WebSharp.Api.Models;

namespace WebSharp.Api.Data;

public class AppDbContext(DbContextOptions<AppDbContext> options) : DbContext(options)
{
    public DbSet<Kullanici> Kullanicilar => Set<Kullanici>();
    public DbSet<FinansKaydi> FinansKayitlari => Set<FinansKaydi>();

    protected override void OnModelCreating(ModelBuilder b)
    {
        b.Entity<Kullanici>(e =>
        {
            e.HasKey(x => x.Id);
            e.HasIndex(x => x.KullaniciAdi).IsUnique();
            e.HasIndex(x => x.Eposta).IsUnique();
            e.Property(x => x.KullaniciAdi).HasMaxLength(50).IsRequired();
            e.Property(x => x.Eposta).HasMaxLength(150);
            e.Property(x => x.AdSoyad).HasMaxLength(100);
            e.Property(x => x.AylikButceLimiti).HasPrecision(18, 2);
        });

        b.Entity<FinansKaydi>(e =>
        {
            e.HasKey(x => x.Id);
            e.Property(x => x.Baslik).HasMaxLength(150).IsRequired();
            e.Property(x => x.Kategori).HasMaxLength(50).IsRequired();
            e.Property(x => x.Not).HasMaxLength(500);
            e.Property(x => x.Tutar).HasPrecision(18, 2);
            e.Property(x => x.Tip).HasConversion<string>().HasMaxLength(10);
            e.HasIndex(x => new { x.KullaniciId, x.Tarih });
            e.HasOne(x => x.Kullanici)
             .WithMany(k => k.Kayitlar)
             .HasForeignKey(x => x.KullaniciId)
             .OnDelete(DeleteBehavior.Cascade);
        });
    }
}
