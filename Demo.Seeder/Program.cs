using Demo.Data;
using Microsoft.EntityFrameworkCore;

var migrate = args.Any(arg => string.Equals(arg, "--migrate", StringComparison.OrdinalIgnoreCase));

var connectionString = DemoDbConnection.Resolve();

var options = new DbContextOptionsBuilder<DemoDbContext>()
    .UseMySql(connectionString, new MariaDbServerVersion(new Version(11, 4, 0)))
    .Options;

await using var db = new DemoDbContext(options);

if (migrate)
{
    // The deployment runs this as an initContainer, so MariaDB may still be
    // starting when the API pod comes up. Retry instead of failing immediately.
    const int attempts = 30;
    for (var attempt = 1; ; attempt++)
    {
        try
        {
            var pending = (await db.Database.GetPendingMigrationsAsync()).ToList();
            if (pending.Count > 0)
            {
                Console.WriteLine($"Applying {pending.Count} pending migration(s)...");
                await db.Database.MigrateAsync();
            }

            break;
        }
        catch (Exception ex) when (attempt < attempts)
        {
            Console.Error.WriteLine(
                $"Database not ready (attempt {attempt}/{attempts}): {ex.Message}");
            await Task.Delay(TimeSpan.FromSeconds(2));
        }
    }
}
else
{
    var pendingMigrations = (await db.Database.GetPendingMigrationsAsync()).ToList();
    if (pendingMigrations.Count > 0)
    {
        Console.Error.WriteLine(
            $"{pendingMigrations.Count} migration(s) are pending. " +
            "Run 'dotnet ef database update --project Demo.Data' first, " +
            "or pass '--migrate' to apply them here.");
        return 1;
    }
}

var seeded = await DemoDbSeeder.SeedAsync(db);
Console.WriteLine(seeded
    ? "Demo data seeded."
    : "Demo data already present; nothing to do.");

return 0;
