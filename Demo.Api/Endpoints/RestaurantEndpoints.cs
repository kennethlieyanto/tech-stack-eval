using Demo.Api.Contracts;
using Demo.Data;
using Demo.Data.Entities;
using Microsoft.EntityFrameworkCore;

namespace Demo.Api.Endpoints;

public static class RestaurantEndpoints
{
    public static IEndpointRouteBuilder MapRestaurantEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/restaurants").WithTags("Restaurants");

        group.MapGet("/", async (DemoDbContext db, CancellationToken cancellationToken) =>
        {
            var restaurants = await db.Restaurants
                .AsNoTracking()
                .Include(restaurant => restaurant.MenuItems)
                .OrderBy(restaurant => restaurant.Name)
                .ToListAsync(cancellationToken);

            return Results.Ok(restaurants.Select(restaurant => restaurant.ToDto()));
        })
        .WithName("GetRestaurants");

        group.MapGet("/{id:int}", async (int id, DemoDbContext db, CancellationToken cancellationToken) =>
        {
            var restaurant = await db.Restaurants
                .AsNoTracking()
                .Include(item => item.MenuItems)
                .FirstOrDefaultAsync(item => item.Id == id, cancellationToken);

            return restaurant is null
                ? Results.NotFound(new { message = $"Restaurant {id} was not found." })
                : Results.Ok(restaurant.ToDetailDto());
        })
        .WithName("GetRestaurant");

        group.MapPost("/", async (RestaurantRequest request, DemoDbContext db, CancellationToken cancellationToken) =>
        {
            var errors = Validate(request);
            if (errors.Count > 0)
            {
                return Results.ValidationProblem(errors);
            }

            var restaurant = new Restaurant
            {
                Name = request.Name.Trim(),
                Description = request.Description?.Trim(),
                Cuisine = request.Cuisine.Trim(),
                Address = request.Address.Trim(),
                Phone = request.Phone?.Trim(),
                ImageUrl = request.ImageUrl?.Trim(),
                Rating = request.Rating,
                IsOpen = request.IsOpen,
            };

            db.Restaurants.Add(restaurant);
            await db.SaveChangesAsync(cancellationToken);

            return Results.Created($"/api/restaurants/{restaurant.Id}", restaurant.ToDetailDto());
        })
        .WithName("CreateRestaurant");

        group.MapPut("/{id:int}", async (int id, RestaurantRequest request, DemoDbContext db, CancellationToken cancellationToken) =>
        {
            var errors = Validate(request);
            if (errors.Count > 0)
            {
                return Results.ValidationProblem(errors);
            }

            var restaurant = await db.Restaurants
                .Include(item => item.MenuItems)
                .FirstOrDefaultAsync(item => item.Id == id, cancellationToken);

            if (restaurant is null)
            {
                return Results.NotFound(new { message = $"Restaurant {id} was not found." });
            }

            restaurant.Name = request.Name.Trim();
            restaurant.Description = request.Description?.Trim();
            restaurant.Cuisine = request.Cuisine.Trim();
            restaurant.Address = request.Address.Trim();
            restaurant.Phone = request.Phone?.Trim();
            restaurant.ImageUrl = request.ImageUrl?.Trim();
            restaurant.Rating = request.Rating;
            restaurant.IsOpen = request.IsOpen;

            await db.SaveChangesAsync(cancellationToken);

            return Results.Ok(restaurant.ToDetailDto());
        })
        .WithName("UpdateRestaurant");

        group.MapDelete("/{id:int}", async (int id, DemoDbContext db, CancellationToken cancellationToken) =>
        {
            var restaurant = await db.Restaurants.FirstOrDefaultAsync(item => item.Id == id, cancellationToken);
            if (restaurant is null)
            {
                return Results.NotFound(new { message = $"Restaurant {id} was not found." });
            }

            // Order items reference menu items with a restricting FK, so clear the
            // restaurant's orders before its menu, then delete the restaurant.
            await using var transaction = await db.Database.BeginTransactionAsync(cancellationToken);

            await db.Orders
                .Where(order => order.RestaurantId == id)
                .ExecuteDeleteAsync(cancellationToken);

            await db.MenuItems
                .Where(item => item.RestaurantId == id)
                .ExecuteDeleteAsync(cancellationToken);

            db.Restaurants.Remove(restaurant);
            await db.SaveChangesAsync(cancellationToken);

            await transaction.CommitAsync(cancellationToken);

            return Results.NoContent();
        })
        .WithName("DeleteRestaurant");

        return app;
    }

    private static Dictionary<string, string[]> Validate(RestaurantRequest request)
    {
        var errors = new Dictionary<string, string[]>();

        if (string.IsNullOrWhiteSpace(request.Name))
        {
            errors["name"] = ["Name is required."];
        }

        if (string.IsNullOrWhiteSpace(request.Cuisine))
        {
            errors["cuisine"] = ["Cuisine is required."];
        }

        if (string.IsNullOrWhiteSpace(request.Address))
        {
            errors["address"] = ["Address is required."];
        }

        if (request.Rating is < 0 or > 5)
        {
            errors["rating"] = ["Rating must be between 0 and 5."];
        }

        return errors;
    }
}
