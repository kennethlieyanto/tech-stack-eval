namespace Demo.ApiClient.Models;

public record RestaurantDto(
    int Id,
    string Name,
    string? Description,
    string Cuisine,
    string Address,
    string? Phone,
    string? ImageUrl,
    double Rating,
    bool IsOpen,
    int MenuItemCount);

public record RestaurantDetailDto(
    int Id,
    string Name,
    string? Description,
    string Cuisine,
    string Address,
    string? Phone,
    string? ImageUrl,
    double Rating,
    bool IsOpen,
    IReadOnlyList<MenuItemDto> MenuItems);

public record MenuItemDto(
    int Id,
    int RestaurantId,
    string Name,
    string? Description,
    string Category,
    decimal Price,
    string? ImageUrl,
    bool IsAvailable);
