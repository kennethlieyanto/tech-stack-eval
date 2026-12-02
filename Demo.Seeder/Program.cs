using Demo.Data;
using Microsoft.EntityFrameworkCore;

var connectionString = DemoDbConnection.Resolve();

var options = new DbContextOptionsBuilder<DemoDbContext>()
    .UseMySql(connectionString, new MariaDbServerVersion(new Version(11, 4, 0)))
    .Options;

await using var db = new DemoDbContext(options);

var pendingMigrations = (await db.Database.GetPendingMigrationsAsync()).ToList();
if (pendingMigrations.Count > 0)
{
    Console.Error.WriteLine(
        $"{pendingMigrations.Count} migration(s) are pending. " +
        "Run 'dotnet ef database update --project Demo.Data' first.");
    return 1;
}

var seeded = await DemoDbSeeder.SeedAsync(db);
Console.WriteLine(seeded
    ? "Demo data seeded."
    : "Demo data already present; nothing to do.");

return 0;
