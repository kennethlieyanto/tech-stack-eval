using Demo.Api.Endpoints;
using Demo.Data;
using Microsoft.EntityFrameworkCore;
using Scalar.AspNetCore;

var builder = WebApplication.CreateBuilder(args);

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
