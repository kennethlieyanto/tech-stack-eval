using Demo.Api.Endpoints;
using Demo.Data;
using Microsoft.EntityFrameworkCore;
using Scalar.AspNetCore;

// Custom options are handled below and kept out of host configuration parsing.
var seedOnly = args.Any(arg => string.Equals(arg, "--seed", StringComparison.OrdinalIgnoreCase));
var hostArgs = args
    .Where(arg => !string.Equals(arg, "--seed", StringComparison.OrdinalIgnoreCase))
    .ToArray();

var builder = WebApplication.CreateBuilder(hostArgs);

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

if (seedOnly)
{
    await using var scope = app.Services.CreateAsyncScope();
    var db = scope.ServiceProvider.GetRequiredService<DemoDbContext>();

    var pendingMigrations = (await db.Database.GetPendingMigrationsAsync()).ToList();
    if (pendingMigrations.Count > 0)
    {
        Console.Error.WriteLine(
            $"{pendingMigrations.Count} migration(s) are pending. " +
            "Run 'dotnet ef database update --project Demo.Data' first.");
        Environment.ExitCode = 1;
        return;
    }

    var seeded = await DemoDbSeeder.SeedAsync(db);
    Console.WriteLine(seeded
        ? "Demo data seeded."
        : "Demo data already present; nothing to do.");

    return;
}

if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
    app.MapScalarApiReference();
}

app.UseCors();

app.MapGet("/", () => Results.Ok(new
{
    name = "Demo.Api",
    description = "Restaurant and menu ordering demo API.",
    docs = "/scalar/v1",
    openApi = "/openapi/v1.json",
}));

app.MapRestaurantEndpoints();
app.MapMenuItemEndpoints();
app.MapOrderEndpoints();

app.Run();
