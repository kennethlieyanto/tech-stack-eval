using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Design;

namespace Demo.Data;

/// <summary>
/// Lets <c>dotnet ef</c> create migrations without booting the API.
/// Override the connection with <c>ConnectionStrings__DemoDb</c> if needed.
/// </summary>
public class DemoDbContextFactory : IDesignTimeDbContextFactory<DemoDbContext>
{
    public DemoDbContext CreateDbContext(string[] args)
    {
        var connectionString = DemoDbConnection.Resolve();

        var options = new DbContextOptionsBuilder<DemoDbContext>()
            .UseMySql(connectionString, new MariaDbServerVersion(new Version(11, 4, 0)))
            .Options;

        return new DemoDbContext(options);
    }
}
