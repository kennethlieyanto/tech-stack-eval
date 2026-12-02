namespace Demo.Data;

public static class DemoDbConnection
{
    public const string Default =
        "Server=localhost;Port=3306;Database=demo_api;User ID=demo;Password=demo";

    /// <summary>
    /// Returns the connection string from <c>ConnectionStrings__DemoDb</c>,
    /// falling back to the local Docker defaults.
    /// </summary>
    public static string Resolve() =>
        Environment.GetEnvironmentVariable("ConnectionStrings__DemoDb") is { Length: > 0 } configured
            ? configured
            : Default;
}
