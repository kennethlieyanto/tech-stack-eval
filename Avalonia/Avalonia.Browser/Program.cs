using System;
using System.Runtime.InteropServices.JavaScript;
using System.Runtime.Versioning;
using System.Threading.Tasks;
using Avalonia;
using Avalonia.Browser;
using Demo.Avalonia;
using Demo.Avalonia.Services;

internal sealed partial class Program
{
    [JSImport("globalThis.foodhubOrigin")]
    private static partial string GetOrigin();

    private static Task Main(string[] args)
    {
#if !DEBUG
        // Browser production builds are served under /avalonia/ and reach the API
        // through the public /api prefix on the same origin.
        if (string.IsNullOrWhiteSpace(Environment.GetEnvironmentVariable("FOODHUB_API_URL")))
        {
            ApiConfig.BaseUrl = $"{GetOrigin()}/api/";
        }
#endif

        return BuildAvaloniaApp()
            .WithInterFont()
            .StartBrowserAppAsync("out");
    }

    public static AppBuilder BuildAvaloniaApp()
        => AppBuilder.Configure<App>();
}