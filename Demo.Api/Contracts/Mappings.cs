using Demo.Data.Entities;

namespace Demo.Api.Contracts;

public static class Mappings
{
    public static RestaurantDto ToDto(this Restaurant restaurant) => new(
        restaurant.Id,
        restaurant.Name,
        restaurant.Description,
        restaurant.Cuisine,
        restaurant.Address,
        restaurant.Phone,
        restaurant.ImageUrl,
        restaurant.Rating,
        restaurant.IsOpen,
        restaurant.MenuItems.Count);

    public static RestaurantDetailDto ToDetailDto(this Restaurant restaurant) => new(
        restaurant.Id,
        restaurant.Name,
        restaurant.Description,
        restaurant.Cuisine,
        restaurant.Address,
        restaurant.Phone,
        restaurant.ImageUrl,
        restaurant.Rating,
        restaurant.IsOpen,
        restaurant.MenuItems
            .OrderBy(item => item.Category)
            .ThenBy(item => item.Name)
            .Select(item => item.ToDto())
            .ToList());

    public static MenuItemDto ToDto(this MenuItem menuItem) => new(
        menuItem.Id,
        menuItem.RestaurantId,
        menuItem.Name,
        menuItem.Description,
        menuItem.Category,
        menuItem.Price,
        menuItem.ImageUrl,
        menuItem.IsAvailable);

    public static OrderDto ToDto(this Order order) => new(
        order.Id,
        order.RestaurantId,
        order.Restaurant.Name,
        order.CustomerName,
        order.TableNumber,
        order.Status.ToString(),
        order.Notes,
        order.Items.Sum(item => item.Quantity),
        order.Total,
        order.CreatedAt,
        order.Items
            .Select(item => new OrderItemDto(
                item.Id,
                item.MenuItemId,
                item.ItemName,
                item.Quantity,
                item.UnitPrice,
                item.LineTotal))
            .ToList());
}
