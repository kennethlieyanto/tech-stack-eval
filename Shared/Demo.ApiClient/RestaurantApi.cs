using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using Demo.ApiClient.Models;

namespace Demo.ApiClient;

public sealed class RestaurantApi(HttpClient http)
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web)
    {
        TypeInfoResolver = ApiJsonContext.Default,
    };

    public async Task<IReadOnlyList<RestaurantDto>> GetRestaurantsAsync(CancellationToken cancellationToken = default)
    {
        return await http.GetFromJsonAsync<List<RestaurantDto>>("api/restaurants", JsonOptions, cancellationToken)
               ?? [];
    }

    public async Task<RestaurantDetailDto?> GetRestaurantAsync(int id, CancellationToken cancellationToken = default)
    {
        using var response = await http.GetAsync($"api/restaurants/{id}", cancellationToken);
        if (response.StatusCode == HttpStatusCode.NotFound)
        {
            return null;
        }

        await EnsureSuccessAsync(response, cancellationToken);
        return await response.Content.ReadFromJsonAsync<RestaurantDetailDto>(JsonOptions, cancellationToken);
    }

    public async Task<IReadOnlyList<OrderDto>> GetOrdersAsync(
        int? restaurantId = null,
        string? status = null,
        CancellationToken cancellationToken = default)
    {
        var query = new List<string>();
        if (restaurantId is not null)
        {
            query.Add($"restaurantId={restaurantId}");
        }

        if (!string.IsNullOrWhiteSpace(status))
        {
            query.Add($"status={Uri.EscapeDataString(status)}");
        }

        var url = query.Count == 0 ? "api/orders" : $"api/orders?{string.Join("&", query)}";
        return await http.GetFromJsonAsync<List<OrderDto>>(url, JsonOptions, cancellationToken) ?? [];
    }

    public async Task<OrderDto?> GetOrderAsync(int id, CancellationToken cancellationToken = default)
    {
        using var response = await http.GetAsync($"api/orders/{id}", cancellationToken);
        if (response.StatusCode == HttpStatusCode.NotFound)
        {
            return null;
        }

        await EnsureSuccessAsync(response, cancellationToken);
        return await response.Content.ReadFromJsonAsync<OrderDto>(JsonOptions, cancellationToken);
    }

    public async Task<OrderDto> CreateOrderAsync(CreateOrderRequest request, CancellationToken cancellationToken = default)
    {
        using var response = await http.PostAsJsonAsync("api/orders", request, JsonOptions, cancellationToken);
        await EnsureSuccessAsync(response, cancellationToken);
        return await response.Content.ReadFromJsonAsync<OrderDto>(JsonOptions, cancellationToken)
               ?? throw new ApiException("The order was created but the response could not be read.");
    }

    public async Task<OrderDto> UpdateOrderStatusAsync(
        int id,
        string status,
        CancellationToken cancellationToken = default)
    {
        using var response = await http.PatchAsJsonAsync(
            $"api/orders/{id}/status",
            new UpdateOrderStatusRequest(status),
            JsonOptions,
            cancellationToken);

        await EnsureSuccessAsync(response, cancellationToken);
        return await response.Content.ReadFromJsonAsync<OrderDto>(JsonOptions, cancellationToken)
               ?? throw new ApiException("The order was updated but the response could not be read.");
    }

    private static async Task EnsureSuccessAsync(HttpResponseMessage response, CancellationToken cancellationToken)
    {
        if (response.IsSuccessStatusCode)
        {
            return;
        }

        throw new ApiException(await ReadErrorAsync(response, cancellationToken), response.StatusCode);
    }

    private static async Task<string> ReadErrorAsync(HttpResponseMessage response, CancellationToken cancellationToken)
    {
        try
        {
            var body = await response.Content.ReadAsStringAsync(cancellationToken);
            using var document = JsonDocument.Parse(body);
            var root = document.RootElement;

            if (root.TryGetProperty("message", out var message) &&
                message.GetString() is { Length: > 0 } text)
            {
                return text;
            }

            if (root.TryGetProperty("errors", out var errors) && errors.ValueKind == JsonValueKind.Object)
            {
                var messages = errors.EnumerateObject()
                    .SelectMany(property => property.Value.ValueKind == JsonValueKind.Array
                        ? property.Value.EnumerateArray().Select(item => item.GetString())
                        : [property.Value.GetString()])
                    .Where(item => !string.IsNullOrWhiteSpace(item));

                var joined = string.Join(" ", messages);
                if (joined.Length > 0)
                {
                    return joined;
                }
            }
        }
        catch (JsonException)
        {
            // Fall through to the generic message.
        }

        return $"The request failed ({(int)response.StatusCode}).";
    }
}

public sealed class ApiException(string message, HttpStatusCode? statusCode = null) : Exception(message)
{
    public HttpStatusCode? StatusCode { get; } = statusCode;
}
