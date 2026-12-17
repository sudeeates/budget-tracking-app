using System.Reflection;
using System.Text;
using System.Text.Json.Serialization;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;
using WebSharp.Api.Data;
using WebSharp.Api.Services;

var builder = WebApplication.CreateBuilder(args);

// ---------- Veritabanı (SQLite: kurulum gerektirmez, websharp.db dosyası oluşur) ----------
builder.Services.AddDbContext<AppDbContext>(o =>
    o.UseSqlite(builder.Configuration.GetConnectionString("Varsayilan")));

// ---------- JWT kimlik doğrulama ----------
var jwtBolumu = builder.Configuration.GetSection("Jwt");
builder.Services.Configure<JwtAyarlari>(jwtBolumu);
var jwt = jwtBolumu.Get<JwtAyarlari>() ?? new JwtAyarlari();
if (Encoding.UTF8.GetByteCount(jwt.Key) < 32)
    throw new InvalidOperationException("Jwt:Key en az 32 byte olmalı (appsettings.json).");

builder.Services
    .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(o =>
    {
        o.MapInboundClaims = false;
        o.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidIssuer = jwt.Issuer,
            ValidateAudience = true,
            ValidAudience = jwt.Audience,
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwt.Key)),
            ValidateLifetime = true,
            ClockSkew = TimeSpan.FromMinutes(1),
            NameClaimType = "unique_name",
        };
    });
builder.Services.AddAuthorization();

// ---------- Servisler ----------
builder.Services.AddSingleton<ISifreServisi, SifreServisi>();
builder.Services.AddSingleton<IJwtServisi, JwtServisi>();
builder.Services.AddScoped<IButceServisi, ButceServisi>();

// ---------- CORS (Flutter Web / emülatör erişimi için) ----------
builder.Services.AddCors(o => o.AddPolicy("Flutter", p =>
{
    var izinli = builder.Configuration.GetSection("Cors:IzinliKaynaklar").Get<string[]>() ?? [];
    if (izinli.Length == 0 || izinli.Contains("*"))
        p.AllowAnyOrigin().AllowAnyHeader().AllowAnyMethod();
    else
        p.WithOrigins(izinli).AllowAnyHeader().AllowAnyMethod();
}));

// ---------- Controller + JSON (camelCase, enum'lar "gider"/"gelir" gibi string) ----------
builder.Services.AddControllers().AddJsonOptions(o =>
{
    o.JsonSerializerOptions.Converters.Add(new JsonStringEnumConverter(System.Text.Json.JsonNamingPolicy.CamelCase));
});

// ---------- Swagger ----------
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(c =>
{
    c.SwaggerDoc("v1", new OpenApiInfo
    {
        Title = "WebSharp API — Akıllı Harcama & Bütçe Takip",
        Version = "v1",
        Description = "Flutter uygulaması için gelir/gider, bütçe limiti ve alarm servisi.",
    });

    var jwtSemasi = new OpenApiSecurityScheme
    {
        Name = "Authorization",
        In = ParameterLocation.Header,
        Type = SecuritySchemeType.Http,
        Scheme = "bearer",
        BearerFormat = "JWT",
        Description = "Önce /api/auth/giris ile token al, sonra buraya yapıştır.",
        Reference = new OpenApiReference { Type = ReferenceType.SecurityScheme, Id = "Bearer" },
    };
    c.AddSecurityDefinition("Bearer", jwtSemasi);
    c.AddSecurityRequirement(new OpenApiSecurityRequirement { [jwtSemasi] = Array.Empty<string>() });

    var xml = Path.Combine(AppContext.BaseDirectory, $"{Assembly.GetExecutingAssembly().GetName().Name}.xml");
    if (File.Exists(xml)) c.IncludeXmlComments(xml);
});

var app = builder.Build();

// ---------- Veritabanını oluştur / güncelle ve örnek verileri ekle ----------
using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
    await db.Database.MigrateAsync();
    await SeedData.CalistirAsync(db, scope.ServiceProvider.GetRequiredService<ISifreServisi>());
}

app.UseSwagger();
app.UseSwaggerUI(c =>
{
    c.SwaggerEndpoint("/swagger/v1/swagger.json", "WebSharp API v1");
    c.DocumentTitle = "WebSharp API";
});

if (!app.Environment.IsDevelopment())
    app.UseHttpsRedirection();

app.UseCors("Flutter");
app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();

app.MapGet("/", () => Results.Redirect("/swagger")).ExcludeFromDescription();

app.Run();

public partial class Program;
