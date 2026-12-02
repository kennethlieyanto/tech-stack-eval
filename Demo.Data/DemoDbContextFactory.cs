using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Design;

namespace Demo.Data;

/// <summary>
/// Lets <c>dotnet ef</c> create migrations without booting the API.
/// Override the connection with <c>ConnectionStrings__DemoDb</c> if needed.
/// </summary>
public class DemoDbContextFactory : IDesignTimeDbContextFactory<DemoDbContext>
{
    private const string DefaultConnectionString =
        "Server=localhost;Port=3306;Database=demo_api;User ID=demo;Password=demo";

    public DemoDbContext CreateDbContext(string[] args)
    {
        var connectionString =
            Environment.GetEnvironmentVariable("ConnectionStrings__DemoDb") ?? DefaultConnectionString;

        var options = new DbContextOptionsBuilder<DemoDbContext>()
            .UseMySql(connectionString, new MariaDbServerVersion(new Version(11, 4, 0)))
            .Options;

        return new DemoDbContext(options);
    }
}
