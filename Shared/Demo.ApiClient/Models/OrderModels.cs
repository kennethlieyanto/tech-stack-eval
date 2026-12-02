namespace Demo.ApiClient.Models;

public record OrderDto(
    int Id,
    int RestaurantId,
    string RestaurantName,
    string CustomerName,
    int? TableNumber,
    string Status,
    string? Notes,
    int ItemCount,
    decimal Total,
    DateTime CreatedAt,
    IReadOnlyList<OrderItemDto> Items);

public record OrderItemDto(
    int Id,
    int MenuItemId,
    string ItemName,
    int Quantity,
    decimal UnitPrice,
    decimal LineTotal);

public record CreateOrderRequest(
    int RestaurantId,
    string CustomerName,
    int? TableNumber,
    string? Notes,
    List<CreateOrderItemRequest> Items);

public record CreateOrderItemRequest(int MenuItemId, int Quantity);

public record UpdateOrderStatusRequest(string Status);
