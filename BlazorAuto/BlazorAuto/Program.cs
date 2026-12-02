using Demo.ApiClient;
using Demo.App.Shared.State;
using Demo.App.Shared.Theme;
using Demo.BlazorAuto.Components;
using MudBlazor.Services;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddRazorComponents()
    .AddInteractiveServerComponents()
    .AddInteractiveWebAssemblyComponents();
builder.Services.AddFoodHubMud();

var apiBaseUrl = builder.Configuration["ApiBaseUrl"] ?? "http://localhost:5231";
builder.Services.AddScoped(_ => new HttpClient { BaseAddress = new Uri(apiBaseUrl) });
builder.Services.AddScoped<RestaurantApi>();
builder.Services.AddScoped<CartState>();

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.UseWebAssemblyDebugging();
}
else
{
    app.UseExceptionHandler("/Error", createScopeForErrors: true);
    app.UseHsts();
}

app.UseStatusCodePagesWithReExecute("/not-found", createScopeForStatusCodePages: true);
app.UseHttpsRedirection();

app.UseAntiforgery();

app.MapStaticAssets();
app.MapRazorComponents<App>()
    .AddInteractiveServerRenderMode()
    .AddInteractiveWebAssemblyRenderMode()
    .AddAdditionalAssemblies(
        typeof(Demo.BlazorAuto.Client._Imports).Assembly,
        typeof(Demo.App.Shared._Imports).Assembly);

app.Run();
