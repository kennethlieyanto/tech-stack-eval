using System.Text.Json.Serialization;
using Demo.ApiClient.Models;

namespace Demo.ApiClient;

[JsonSourceGenerationOptions(PropertyNamingPolicy = JsonKnownNamingPolicy.CamelCase)]
[JsonSerializable(typeof(RestaurantDto))]
[JsonSerializable(typeof(List<RestaurantDto>))]
[JsonSerializable(typeof(RestaurantDetailDto))]
[JsonSerializable(typeof(MenuItemDto))]
[JsonSerializable(typeof(List<MenuItemDto>))]
[JsonSerializable(typeof(OrderDto))]
[JsonSerializable(typeof(List<OrderDto>))]
[JsonSerializable(typeof(OrderItemDto))]
[JsonSerializable(typeof(CreateOrderRequest))]
[JsonSerializable(typeof(UpdateOrderStatusRequest))]
internal sealed partial class ApiJsonContext : JsonSerializerContext
{
}
