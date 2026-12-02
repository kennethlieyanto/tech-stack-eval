using Demo.ApiClient;
using Demo.App.Shared.State;
using Demo.App.Shared.Theme;
using Demo.BlazorWasmPWA;
using Microsoft.AspNetCore.Components.Web;
using Microsoft.AspNetCore.Components.WebAssembly.Hosting;
using MudBlazor.Services;

var builder = WebAssemblyHostBuilder.CreateDefault(args);
builder.RootComponents.Add<App>("#app");
builder.RootComponents.Add<HeadOutlet>("head::after");

builder.Services.AddFoodHubMud();

var apiBaseUrl = builder.Configuration["ApiBaseUrl"] ?? "http://localhost:5231";
builder.Services.AddScoped(_ => new HttpClient { BaseAddress = new Uri(apiBaseUrl) });
builder.Services.AddScoped<RestaurantApi>();
builder.Services.AddScoped<CartState>();

await builder.Build().RunAsync();
