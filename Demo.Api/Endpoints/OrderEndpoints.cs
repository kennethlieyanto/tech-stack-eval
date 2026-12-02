using Demo.Api.Contracts;
using Demo.Data;
using Demo.Data.Entities;
using Microsoft.EntityFrameworkCore;

namespace Demo.Api.Endpoints;

public static class OrderEndpoints
{
    public static IEndpointRouteBuilder MapOrderEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/orders").WithTags("Orders");

        group.MapGet("/", async (
            DemoDbContext db,
            int? restaurantId,
            string? status,
            CancellationToken cancellationToken) =>
        {
            var query = db.Orders
                .AsNoTracking()
                .Include(order => order.Restaurant)
                .Include(order => order.Items)
                .AsQueryable();

            if (restaurantId is not null)
            {
                query = query.Where(order => order.RestaurantId == restaurantId);
            }

            if (!string.IsNullOrWhiteSpace(status))
            {
                if (!TryParseStatus(status, out var orderStatus))
                {
                    return Results.BadRequest(new
                    {
                        message = $"Unknown status '{status}'. Use one of: {string.Join(", ", Enum.GetNames<OrderStatus>())}.",
                    });
                }

                query = query.Where(order => order.Status == orderStatus);
            }

            var orders = await query
                .OrderByDescending(order => order.CreatedAt)
                .ToListAsync(cancellationToken);

            return Results.Ok(orders.Select(order => order.ToDto()));
        })
        .WithName("GetOrders");

        group.MapGet("/{id:int}", async (int id, DemoDbContext db, CancellationToken cancellationToken) =>
        {
            var order = await db.Orders
                .AsNoTracking()
                .Include(item => item.Restaurant)
                .Include(item => item.Items)
                .FirstOrDefaultAsync(item => item.Id == id, cancellationToken);

            return order is null
                ? Results.NotFound(new { message = $"Order {id} was not found." })
                : Results.Ok(order.ToDto());
        })
        .WithName("GetOrder");

        group.MapPost("/", async (CreateOrderRequest request, DemoDbContext db, CancellationToken cancellationToken) =>
        {
            var errors = Validate(request);
            if (errors.Count > 0)
            {
                return Results.ValidationProblem(errors);
            }

            var restaurant = await db.Restaurants
                .AsNoTracking()
                .FirstOrDefaultAsync(item => item.Id == request.RestaurantId, cancellationToken);

            if (restaurant is null)
            {
                return Results.NotFound(new { message = $"Restaurant {request.RestaurantId} was not found." });
            }

            var requestedIds = request.Items.Select(item => item.MenuItemId).Distinct().ToList();
            var menuItems = await db.MenuItems
                .Where(item => requestedIds.Contains(item.Id))
                .ToDictionaryAsync(item => item.Id, cancellationToken);

            var missingIds = requestedIds.Except(menuItems.Keys).ToList();
            if (missingIds.Count > 0)
            {
                return Results.BadRequest(new
                {
                    message = $"Unknown menu item(s): {string.Join(", ", missingIds)}.",
                });
            }

            var wrongRestaurant = menuItems.Values
                .Where(item => item.RestaurantId != request.RestaurantId)
                .Select(item => item.Id)
                .ToList();
            if (wrongRestaurant.Count > 0)
            {
                return Results.BadRequest(new
                {
                    message = $"Menu item(s) {string.Join(", ", wrongRestaurant)} do not belong to restaurant {request.RestaurantId}.",
                });
            }

            var unavailable = menuItems.Values
                .Where(item => !item.IsAvailable)
                .Select(item => item.Name)
                .ToList();
            if (unavailable.Count > 0)
            {
                return Results.BadRequest(new
                {
                    message = $"Not currently available: {string.Join(", ", unavailable)}.",
                });
            }

            var order = new Order
            {
                RestaurantId = request.RestaurantId,
                CustomerName = request.CustomerName.Trim(),
                TableNumber = request.TableNumber,
                Notes = request.Notes?.Trim(),
                Status = OrderStatus.Pending,
                Items = request.Items.Select(item =>
                {
                    var menuItem = menuItems[item.MenuItemId];
                    return new OrderItem
                    {
                        MenuItemId = menuItem.Id,
                        ItemName = menuItem.Name,
                        Quantity = item.Quantity,
                        UnitPrice = menuItem.Price,
                    };
                }).ToList(),
            };

            db.Orders.Add(order);
            await db.SaveChangesAsync(cancellationToken);

            var created = await db.Orders
                .AsNoTracking()
                .Include(item => item.Restaurant)
                .Include(item => item.Items)
                .FirstAsync(item => item.Id == order.Id, cancellationToken);

            return Results.Created($"/api/orders/{order.Id}", created.ToDto());
        })
        .WithName("CreateOrder");

        group.MapPatch("/{id:int}/status", async (
            int id,
            UpdateOrderStatusRequest request,
            DemoDbContext db,
            CancellationToken cancellationToken) =>
        {
            if (!TryParseStatus(request.Status, out var status))
            {
                return Results.BadRequest(new
                {
                    message = $"Unknown status '{request.Status}'. Use one of: {string.Join(", ", Enum.GetNames<OrderStatus>())}.",
                });
            }

            var order = await db.Orders
                .Include(item => item.Restaurant)
                .Include(item => item.Items)
                .FirstOrDefaultAsync(item => item.Id == id, cancellationToken);

            if (order is null)
            {
                return Results.NotFound(new { message = $"Order {id} was not found." });
            }

            order.Status = status;
            await db.SaveChangesAsync(cancellationToken);

            return Results.Ok(order.ToDto());
        })
        .WithName("UpdateOrderStatus");

        group.MapDelete("/{id:int}", async (int id, DemoDbContext db, CancellationToken cancellationToken) =>
        {
            var order = await db.Orders.FirstOrDefaultAsync(item => item.Id == id, cancellationToken);
            if (order is null)
            {
                return Results.NotFound(new { message = $"Order {id} was not found." });
            }

            db.Orders.Remove(order);
            await db.SaveChangesAsync(cancellationToken);

            return Results.NoContent();
        })
        .WithName("DeleteOrder");

        return app;
    }

    private static bool TryParseStatus(string value, out OrderStatus status) =>
        Enum.TryParse(value, ignoreCase: true, out status) && Enum.IsDefined(status);

    private static Dictionary<string, string[]> Validate(CreateOrderRequest request)
    {
        var errors = new Dictionary<string, string[]>();

        if (string.IsNullOrWhiteSpace(request.CustomerName))
        {
            errors["customerName"] = ["Customer name is required."];
        }

        if (request.Items is not { Count: > 0 })
        {
            errors["items"] = ["An order needs at least one item."];
        }
        else if (request.Items.Any(item => item.Quantity <= 0))
        {
            errors["items"] = ["Every item needs a quantity of at least 1."];
        }

        return errors;
    }
}
