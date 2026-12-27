using System.Net.Http.Headers;
using System.Security.Claims;
using System.Security.Cryptography;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;

var builder = WebApplication.CreateBuilder(args);
var clientId = builder.Configuration["Google:ClientId"];
var secret = builder.Configuration["Google:ClientSecret"];
var configured = !string.IsNullOrWhiteSpace(clientId) && !string.IsNullOrWhiteSpace(secret);

builder.Services.AddDistributedMemoryCache();
builder.Services.AddSession(options =>
{
    options.Cookie.IsEssential = true;
    options.IdleTimeout = TimeSpan.FromMinutes(55);
});
builder.Services.AddHttpClient();
builder.Services.AddAuthorization();
var auth = builder.Services.AddAuthentication(CookieAuthenticationDefaults.AuthenticationScheme)
    .AddCookie(options =>
    {
        options.SlidingExpiration = false;
        options.ExpireTimeSpan = TimeSpan.FromMinutes(55);
    });

if (configured)
{
    auth.AddOAuth("Google", options =>
    {
        options.ClientId = clientId!;
        options.ClientSecret = secret!;
        options.CallbackPath = "/oauth/callback";
        options.AuthorizationEndpoint = "https://accounts.google.com/o/oauth2/v2/auth";
        options.TokenEndpoint = "https://oauth2.googleapis.com/token";
        options.UsePkce = true;
        options.Scope.Add("https://www.googleapis.com/auth/googlehealth.activity_and_fitness.readonly");
        options.Scope.Add("https://www.googleapis.com/auth/googlehealth.health_metrics_and_measurements.readonly");
        options.Events.OnCreatingTicket = context =>
        {
            var key = Convert.ToHexString(RandomNumberGenerator.GetBytes(32));
            context.Identity!.AddClaim(new Claim("session", key));
            context.HttpContext.Session.SetString(key, context.AccessToken!);
            return Task.CompletedTask;
        };
        options.Events.OnRemoteFailure = context =>
        {
            context.HandleResponse();
            context.Response.Redirect("/?error=login");
            return Task.CompletedTask;
        };
    });
}

var app = builder.Build();
if (builder.Configuration["IngressHost"] is string ingressHost)
{
    // The upstream proxy terminates TLS. Pin the public origin used for OAuth redirects.
    app.Use(async (context, next) =>
    {
        context.Request.Scheme = "https";
        context.Request.Host = new HostString(ingressHost);
        await next();
    });
}
app.Use(async (context, next) =>
{
    context.Response.Headers.CacheControl = "no-store";
    context.Response.Headers.ContentSecurityPolicy = "default-src 'self'; base-uri 'none'; frame-ancestors 'none'";
    await next();
});
app.UseDefaultFiles();
app.UseStaticFiles();
app.UseSession();
app.UseAuthentication();
app.UseAuthorization();

app.MapGet("/login", () => configured
    ? Results.Challenge(new AuthenticationProperties { RedirectUri = "/" }, ["Google"])
    : Results.Redirect("/?error=config"));

app.MapPost("/logout", async (HttpContext context) =>
{
    context.Session.Clear();
    await context.SignOutAsync();
    return Results.Redirect("/");
});

app.MapGet("/api/{collection}", async (string collection, HttpContext context, IHttpClientFactory factory,
    string? pageToken, CancellationToken cancellation) =>
{
    var key = context.User.FindFirstValue("session");
    if (key == null || context.Session.GetString(key) is not string token)
        return Results.Unauthorized();

    var dataType = collection switch
    {
        "exercises" => "exercise",
        "weight" => "weight",
        "body-fat" => "body-fat",
        "height" => "height",
        _ => null
    };
    if (dataType == null) return Results.NotFound();

    var url = $"https://health.googleapis.com/v4/users/me/dataTypes/{dataType}/dataPoints?pageSize=20";
    if (!string.IsNullOrEmpty(pageToken))
        url += "&pageToken=" + Uri.EscapeDataString(pageToken);

    using var request = new HttpRequestMessage(HttpMethod.Get, url);
    request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", token);
    using var client = factory.CreateClient();
    try
    {
        using var response = await client.SendAsync(request, cancellation);
        if (!response.IsSuccessStatusCode)
            return Results.StatusCode((int)response.StatusCode);
        return Results.Content(await response.Content.ReadAsStringAsync(cancellation), "application/json");
    }
    catch (HttpRequestException) { return Results.StatusCode(502); }
    catch (TaskCanceledException) when (!cancellation.IsCancellationRequested)
    {
        return Results.StatusCode(504);
    }
});
app.Run();
