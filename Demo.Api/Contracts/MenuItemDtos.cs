namespace Demo.Api.Contracts;

public record MenuItemDto(
    int Id,
    int RestaurantId,
    string Name,
    string? Description,
    string Category,
    decimal Price,
    string? ImageUrl,
    bool IsAvailable);

public record MenuItemRequest(
    string Name,
    string? Description,
    string Category,
    decimal Price,
    string? ImageUrl,
    bool IsAvailable);
