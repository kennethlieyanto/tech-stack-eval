using Demo.Api.Contracts;
using Demo.Data;
using Demo.Data.Entities;
using Microsoft.EntityFrameworkCore;

namespace Demo.Api.Endpoints;

public static class MenuItemEndpoints
{
    public static IEndpointRouteBuilder MapMenuItemEndpoints(this IEndpointRouteBuilder app)
    {
        var restaurantMenu = app.MapGroup("/api/restaurants/{restaurantId:int}/menu").WithTags("Menu");

        restaurantMenu.MapGet("/", async (int restaurantId, DemoDbContext db, CancellationToken cancellationToken) =>
        {
            if (!await db.Restaurants.AnyAsync(restaurant => restaurant.Id == restaurantId, cancellationToken))
            {
                return Results.NotFound(new { message = $"Restaurant {restaurantId} was not found." });
            }

            var menu = await db.MenuItems
                .AsNoTracking()
                .Where(item => item.RestaurantId == restaurantId)
                .OrderBy(item => item.Category)
                .ThenBy(item => item.Name)
                .ToListAsync(cancellationToken);

            return Results.Ok(menu.Select(item => item.ToDto()));
        })
        .WithName("GetRestaurantMenu");

        restaurantMenu.MapPost("/", async (int restaurantId, MenuItemRequest request, DemoDbContext db, CancellationToken cancellationToken) =>
        {
            var errors = Validate(request);
            if (errors.Count > 0)
            {
                return Results.ValidationProblem(errors);
            }

            if (!await db.Restaurants.AnyAsync(restaurant => restaurant.Id == restaurantId, cancellationToken))
            {
                return Results.NotFound(new { message = $"Restaurant {restaurantId} was not found." });
            }

            var menuItem = new MenuItem
            {
                RestaurantId = restaurantId,
                Name = request.Name.Trim(),
                Description = request.Description?.Trim(),
                Category = request.Category.Trim(),
                Price = request.Price,
                ImageUrl = request.ImageUrl?.Trim(),
                IsAvailable = request.IsAvailable,
            };

            db.MenuItems.Add(menuItem);
            await db.SaveChangesAsync(cancellationToken);

            return Results.Created($"/api/menu-items/{menuItem.Id}", menuItem.ToDto());
        })
        .WithName("CreateMenuItem");

        var menuItems = app.MapGroup("/api/menu-items").WithTags("Menu");

        menuItems.MapPut("/{id:int}", async (int id, MenuItemRequest request, DemoDbContext db, CancellationToken cancellationToken) =>
        {
            var errors = Validate(request);
            if (errors.Count > 0)
            {
                return Results.ValidationProblem(errors);
            }

            var menuItem = await db.MenuItems.FirstOrDefaultAsync(item => item.Id == id, cancellationToken);
            if (menuItem is null)
            {
                return Results.NotFound(new { message = $"Menu item {id} was not found." });
            }

            menuItem.Name = request.Name.Trim();
            menuItem.Description = request.Description?.Trim();
            menuItem.Category = request.Category.Trim();
            menuItem.Price = request.Price;
            menuItem.ImageUrl = request.ImageUrl?.Trim();
            menuItem.IsAvailable = request.IsAvailable;

            await db.SaveChangesAsync(cancellationToken);

            return Results.Ok(menuItem.ToDto());
        })
        .WithName("UpdateMenuItem");

        menuItems.MapDelete("/{id:int}", async (int id, DemoDbContext db, CancellationToken cancellationToken) =>
        {
            var menuItem = await db.MenuItems.FirstOrDefaultAsync(item => item.Id == id, cancellationToken);
            if (menuItem is null)
            {
                return Results.NotFound(new { message = $"Menu item {id} was not found." });
            }

            db.MenuItems.Remove(menuItem);

            try
            {
                await db.SaveChangesAsync(cancellationToken);
            }
            catch (DbUpdateException)
            {
                return Results.Conflict(new
                {
                    message = "This menu item is referenced by existing orders. Mark it unavailable instead.",
                });
            }

            return Results.NoContent();
        })
        .WithName("DeleteMenuItem");

        return app;
    }

    private static Dictionary<string, string[]> Validate(MenuItemRequest request)
    {
        var errors = new Dictionary<string, string[]>();

        if (string.IsNullOrWhiteSpace(request.Name))
        {
            errors["name"] = ["Name is required."];
        }

        if (string.IsNullOrWhiteSpace(request.Category))
        {
            errors["category"] = ["Category is required."];
        }

        if (request.Price < 0)
        {
            errors["price"] = ["Price cannot be negative."];
        }

        return errors;
    }
}
