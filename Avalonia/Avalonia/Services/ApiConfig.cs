namespace Demo.Avalonia.Services;

public static class ApiConfig
{
    public static string BaseUrl { get; set; } =
        Environment.GetEnvironmentVariable("FOODHUB_API_URL") ?? "http://localhost:5231";
}
