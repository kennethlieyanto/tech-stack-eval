using Demo.Data.Entities;
using Microsoft.EntityFrameworkCore;

namespace Demo.Data;

public class DemoDbContext(DbContextOptions<DemoDbContext> options) : DbContext(options)
{
    public DbSet<Restaurant> Restaurants => Set<Restaurant>();

    public DbSet<MenuItem> MenuItems => Set<MenuItem>();

    public DbSet<Order> Orders => Set<Order>();

    public DbSet<OrderItem> OrderItems => Set<OrderItem>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Restaurant>(entity =>
        {
            entity.Property(r => r.Name).HasMaxLength(120).IsRequired();
            entity.Property(r => r.Description).HasMaxLength(500);
            entity.Property(r => r.Cuisine).HasMaxLength(80).IsRequired();
            entity.Property(r => r.Address).HasMaxLength(200).IsRequired();
            entity.Property(r => r.Phone).HasMaxLength(40);
            entity.Property(r => r.ImageUrl).HasMaxLength(500);
            entity.HasIndex(r => r.Name);
        });

        modelBuilder.Entity<MenuItem>(entity =>
        {
            entity.Property(m => m.Name).HasMaxLength(120).IsRequired();
            entity.Property(m => m.Description).HasMaxLength(500);
            entity.Property(m => m.Category).HasMaxLength(60).IsRequired();
            entity.Property(m => m.Price).HasPrecision(10, 2);
            entity.Property(m => m.ImageUrl).HasMaxLength(500);
            entity.HasIndex(m => new { m.RestaurantId, m.Name });

            entity.HasOne(m => m.Restaurant)
                .WithMany(r => r.MenuItems)
                .HasForeignKey(m => m.RestaurantId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<Order>(entity =>
        {
            entity.Property(o => o.CustomerName).HasMaxLength(120).IsRequired();
            entity.Property(o => o.Notes).HasMaxLength(500);
            entity.Property(o => o.Status)
                .HasConversion<string>()
                .HasMaxLength(20)
                .IsRequired();
            entity.HasIndex(o => new { o.RestaurantId, o.Status });

            entity.HasOne(o => o.Restaurant)
                .WithMany(r => r.Orders)
                .HasForeignKey(o => o.RestaurantId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<OrderItem>(entity =>
        {
            entity.Property(i => i.ItemName).HasMaxLength(120).IsRequired();
            entity.Property(i => i.UnitPrice).HasPrecision(10, 2);

            entity.HasOne(i => i.Order)
                .WithMany(o => o.Items)
                .HasForeignKey(i => i.OrderId)
                .OnDelete(DeleteBehavior.Cascade);

            // Keep order history intact if a menu item is deleted.
            entity.HasOne(i => i.MenuItem)
                .WithMany(m => m.OrderItems)
                .HasForeignKey(i => i.MenuItemId)
                .OnDelete(DeleteBehavior.Restrict);
        });
    }

    public override int SaveChanges()
    {
        ApplyTimestamps();
        return base.SaveChanges();
    }

    public override Task<int> SaveChangesAsync(CancellationToken cancellationToken = default)
    {
        ApplyTimestamps();
        return base.SaveChangesAsync(cancellationToken);
    }

    private void ApplyTimestamps()
    {
        var now = DateTime.UtcNow;

        foreach (var entry in ChangeTracker.Entries<IHasTimestamps>())
        {
            if (entry.State == EntityState.Added)
            {
                entry.Entity.CreatedAt = now;
                entry.Entity.UpdatedAt = now;
            }
            else if (entry.State == EntityState.Modified)
            {
                entry.Entity.UpdatedAt = now;
            }
        }
    }
}
