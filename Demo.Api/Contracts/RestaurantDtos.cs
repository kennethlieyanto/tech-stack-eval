namespace Demo.Api.Contracts;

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

public record RestaurantRequest(
    string Name,
    string? Description,
    string Cuisine,
    string Address,
    string? Phone,
    string? ImageUrl,
    double Rating,
    bool IsOpen);
