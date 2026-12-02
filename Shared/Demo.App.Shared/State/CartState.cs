using Demo.ApiClient.Models;

namespace Demo.App.Shared.State;

public sealed class CartState
{
    private readonly List<CartLine> _lines = [];

    public event Action? Changed;

    public int? RestaurantId { get; private set; }

    public string? RestaurantName { get; private set; }

    public IReadOnlyList<CartLine> Lines => _lines;

    public bool IsEmpty => _lines.Count == 0;

    public int TotalItems => _lines.Sum(line => line.Quantity);

    public decimal Subtotal => _lines.Sum(line => line.LineTotal);

    public bool BelongsTo(int restaurantId) => RestaurantId is null || RestaurantId == restaurantId;

    public void Add(RestaurantDetailDto restaurant, MenuItemDto item)
    {
        if (RestaurantId is not null && RestaurantId != restaurant.Id)
        {
            Clear(notify: false);
        }

        RestaurantId = restaurant.Id;
        RestaurantName = restaurant.Name;

        var existing = _lines.FirstOrDefault(line => line.MenuItem.Id == item.Id);
        if (existing is null)
        {
            _lines.Add(new CartLine(item, 1));
        }
        else
        {
            existing.Quantity++;
        }

        Notify();
    }

    public void Increment(int menuItemId)
    {
        var line = _lines.FirstOrDefault(item => item.MenuItem.Id == menuItemId);
        if (line is null)
        {
            return;
        }

        line.Quantity++;
        Notify();
    }

    public void Decrement(int menuItemId)
    {
        var line = _lines.FirstOrDefault(item => item.MenuItem.Id == menuItemId);
        if (line is null)
        {
            return;
        }

        line.Quantity--;
        if (line.Quantity <= 0)
        {
            _lines.Remove(line);
        }

        if (_lines.Count == 0)
        {
            RestaurantId = null;
            RestaurantName = null;
        }

        Notify();
    }

    public void Remove(int menuItemId)
    {
        var line = _lines.FirstOrDefault(item => item.MenuItem.Id == menuItemId);
        if (line is null)
        {
            return;
        }

        _lines.Remove(line);
        if (_lines.Count == 0)
        {
            RestaurantId = null;
            RestaurantName = null;
        }

        Notify();
    }

    public void Clear() => Clear(notify: true);

    private void Clear(bool notify)
    {
        _lines.Clear();
        RestaurantId = null;
        RestaurantName = null;

        if (notify)
        {
            Notify();
        }
    }

    private void Notify() => Changed?.Invoke();
}

public sealed class CartLine(MenuItemDto menuItem, int quantity)
{
    public MenuItemDto MenuItem { get; } = menuItem;

    public int Quantity { get; set; } = quantity;

    public decimal LineTotal => MenuItem.Price * Quantity;
}
