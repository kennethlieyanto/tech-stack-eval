using Demo.Data.Entities;
using Microsoft.EntityFrameworkCore;

namespace Demo.Data;

public static class DemoDbSeeder
{
    /// <summary>Adds demo data the first time the database is created.</summary>
    /// <returns><c>true</c> when demo data was inserted; <c>false</c> when it already existed.</returns>
    public static async Task<bool> SeedAsync(DemoDbContext db, CancellationToken cancellationToken = default)
    {
        if (await db.Restaurants.AnyAsync(cancellationToken))
        {
            return false;
        }

        var trattoria = new Restaurant
        {
            Name = "Trattoria Nonna",
            Description = "Family-run Italian kitchen with wood-fired pizza and fresh pasta.",
            Cuisine = "Italian",
            Address = "18 Olive Street",
            Phone = "+1 555 0101",
            ImageUrl = Image("trattoria"),
            Rating = 4.7,
            IsOpen = true,
            MenuItems =
            [
                Item("Margherita Pizza", "Tomato, mozzarella, basil.", "Mains", 12.50m, "pizza-margherita"),
                Item("Cacio e Pepe", "Pecorino, black pepper, fresh tonnarelli.", "Mains", 14.00m, "cacio-e-pepe"),
                Item("Bruschetta", "Grilled bread, tomato, garlic, olive oil.", "Starters", 6.50m, "bruschetta"),
                Item("Tiramisu", "Espresso-soaked ladyfingers and mascarpone.", "Desserts", 7.00m, "tiramisu"),
                Item("Sparkling Water", "Chilled 500 ml bottle.", "Drinks", 3.00m, "sparkling-water"),
            ],
        };

        var smokehouse = new Restaurant
        {
            Name = "Smoke & Barrel",
            Description = "Low-and-slow BBQ, craft beer, and generous sides.",
            Cuisine = "Barbecue",
            Address = "402 Hickory Lane",
            Phone = "+1 555 0102",
            ImageUrl = Image("smokehouse"),
            Rating = 4.5,
            IsOpen = true,
            MenuItems =
            [
                Item("Pulled Pork Plate", "Twelve-hour smoked pork with two sides.", "Mains", 16.00m, "pulled-pork"),
                Item("Half Rack Ribs", "Sticky glaze, pickles, and slaw.", "Mains", 21.00m, "ribs"),
                Item("Loaded Fries", "Cheddar, jalapeño, and smoked mayo.", "Starters", 8.00m, "loaded-fries"),
                Item("Cornbread", "Honey butter on the side.", "Sides", 4.50m, "cornbread"),
                Item("Craft Lemonade", "House-made with fresh lemons.", "Drinks", 4.00m, "lemonade"),
            ],
        };

        var greenBowl = new Restaurant
        {
            Name = "Green Bowl",
            Description = "Seasonal bowls, smoothies, and vegetarian comfort food.",
            Cuisine = "Healthy",
            Address = "7 Market Square",
            Phone = "+1 555 0103",
            ImageUrl = Image("greenbowl"),
            Rating = 4.8,
            IsOpen = false,
            MenuItems =
            [
                Item("Harvest Bowl", "Roasted squash, quinoa, kale, tahini.", "Mains", 13.50m, "harvest-bowl"),
                Item("Falafel Wrap", "Crispy falafel, hummus, pickled onion.", "Mains", 11.00m, "falafel-wrap"),
                Item("Miso Soup", "White miso, tofu, scallion.", "Starters", 5.00m, "miso-soup"),
                Item("Berry Smoothie", "Banana, berries, oat milk.", "Drinks", 6.50m, "berry-smoothie"),
            ],
        };

        db.Restaurants.AddRange(trattoria, smokehouse, greenBowl);
        await db.SaveChangesAsync(cancellationToken);

        var pizza = trattoria.MenuItems.First(m => m.Name == "Margherita Pizza");
        var ribs = smokehouse.MenuItems.First(m => m.Name == "Half Rack Ribs");
        var lemonade = smokehouse.MenuItems.First(m => m.Name == "Craft Lemonade");

        db.Orders.AddRange(
            new Order
            {
                RestaurantId = trattoria.Id,
                CustomerName = "Maya",
                TableNumber = 4,
                Status = OrderStatus.Preparing,
                Notes = "One pizza without basil.",
                Items =
                [
                    new OrderItem { MenuItemId = pizza.Id, ItemName = pizza.Name, Quantity = 2, UnitPrice = pizza.Price },
                ],
            },
            new Order
            {
                RestaurantId = smokehouse.Id,
                CustomerName = "Jonas",
                TableNumber = 12,
                Status = OrderStatus.Ready,
                Items =
                [
                    new OrderItem { MenuItemId = ribs.Id, ItemName = ribs.Name, Quantity = 1, UnitPrice = ribs.Price },
                    new OrderItem { MenuItemId = lemonade.Id, ItemName = lemonade.Name, Quantity = 2, UnitPrice = lemonade.Price },
                ],
            });

        await db.SaveChangesAsync(cancellationToken);
        return true;
    }

    private static string Image(string seed) => $"https://picsum.photos/seed/{seed}/640/420";

    private static MenuItem Item(string name, string description, string category, decimal price, string seed) => new()
    {
        Name = name,
        Description = description,
        Category = category,
        Price = price,
        ImageUrl = Image(seed),
        IsAvailable = true,
    };
}
