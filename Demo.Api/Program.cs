using Demo.Api.Endpoints;
using Demo.Data;
using Microsoft.EntityFrameworkCore;
using Scalar.AspNetCore;

var builder = WebApplication.CreateBuilder(args);

// The gateway exposes the API under /api. Scalar needs this to build the
// "try it" requests; locally the prefix is empty.
var publicApiPrefix = (builder.Configuration["PublicApiPrefix"] ?? string.Empty).TrimEnd('/');

builder.Services.AddOpenApi();

var connectionString = builder.Configuration.GetConnectionString("DemoDb")
    ?? throw new InvalidOperationException("Connection string 'DemoDb' is not configured.");

// Explicit MariaDB version keeps EF from opening a connection during configuration.
builder.Services.AddDbContext<DemoDbContext>(options =>
    options.UseMySql(connectionString, new MariaDbServerVersion(new Version(11, 4, 0))));

// The demo UI may be served from any local port.
builder.Services.AddCors(options =>
    options.AddDefaultPolicy(policy => policy
        .AllowAnyOrigin()
        .AllowAnyHeader()
        .AllowAnyMethod()));

var app = builder.Build();

// The docs are intentionally available in every environment so the demo
// preview can expose them. The gateway serves this from /docs.
app.MapOpenApi("/docs/openapi/{documentName}.json");
app.MapScalarApiReference("/docs", options =>
{
    options.WithOpenApiRoutePattern("/docs/openapi/{documentName}.json");
    if (publicApiPrefix.Length > 0)
    {
        options.AddServer(publicApiPrefix);
    }
});

app.UseCors();

app.MapGet("/", () => Results.Ok(new
{
    name = "Demo.Api",
    description = "Restaurant and menu ordering demo API.",
    docs = "/docs",
    openApi = "/docs/openapi/v1.json",
}));

app.MapRestaurantEndpoints();
app.MapMenuItemEndpoints();
app.MapOrderEndpoints();

app.Run();
