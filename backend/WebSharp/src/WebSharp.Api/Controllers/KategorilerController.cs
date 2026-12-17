using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using WebSharp.Api.Models;

namespace WebSharp.Api.Controllers;

[Route("api/kategoriler")]
public class KategorilerController : ApiControllerBase
{
    /// <summary>Filtre çipleri için tüm kategoriler ("Tümü" dahil).</summary>
    [AllowAnonymous]
    [HttpGet]
    public ActionResult<IReadOnlyList<string>> Listele() => Ok(Kategoriler.Hepsi);

    /// <summary>Gider formundaki açılır liste için kategoriler.</summary>
    [AllowAnonymous]
    [HttpGet("gider")]
    public ActionResult<IEnumerable<string>> GiderKategorileri() => Ok(Kategoriler.GiderKategorileri);
}
