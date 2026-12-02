using System.Collections.ObjectModel;
using Avalonia;
using Avalonia.Media;
using CommunityToolkit.Mvvm.ComponentModel;
using Demo.ApiClient.Models;
using Demo.Avalonia.Helpers;

namespace Demo.Avalonia.ViewModels;

public partial class CartLine(MenuItemDto menuItem, int quantity) : ObservableObject
{
    public MenuItemDto MenuItem { get; } = menuItem;

    [ObservableProperty]
    private int quantity = quantity;

    public decimal LineTotal => MenuItem.Price * Quantity;

    public string PriceText => $"{Display.Money(MenuItem.Price)} each";

    public string LineTotalText => Display.Money(LineTotal);

    public string SummaryText => $"{Quantity} × {MenuItem.Name}";

    public string Initials => Display.Initials(MenuItem.Name);

    public IBrush FallbackBrush => Palette.For(MenuItem.Id);

    partial void OnQuantityChanged(int value)
    {
        OnPropertyChanged(nameof(LineTotal));
        OnPropertyChanged(nameof(LineTotalText));
        OnPropertyChanged(nameof(SummaryText));
    }
}

public partial class CartModel : ObservableObject
{
    public ObservableCollection<CartLine> Lines { get; } = [];

    public event Action? Changed;

    public int? RestaurantId { get; private set; }

    public string? RestaurantName { get; private set; }

    public bool IsEmpty => Lines.Count == 0;

    public bool HasItems => !IsEmpty;

    public int TotalItems => Lines.Sum(line => line.Quantity);

    public decimal Subtotal => Lines.Sum(line => line.LineTotal);

    public string SubtotalText => Display.Money(Subtotal);

    public string ItemCountText => $"{TotalItems} item{(TotalItems == 1 ? string.Empty : "s")}";

    public bool BelongsTo(int restaurantId) => RestaurantId is null || RestaurantId == restaurantId;

    public void Add(RestaurantDetailDto restaurant, MenuItemDto item)
    {
        if (RestaurantId is not null && RestaurantId != restaurant.Id)
        {
            Clear(notify: false);
        }

        RestaurantId = restaurant.Id;
        RestaurantName = restaurant.Name;

        var existing = Lines.FirstOrDefault(line => line.MenuItem.Id == item.Id);
        if (existing is null)
        {
            var line = new CartLine(item, 1);
            line.PropertyChanged += HandleLineChanged;
            Lines.Add(line);
        }
        else
        {
            existing.Quantity++;
        }

        Notify();
    }

    public void SetQuantity(CartLine line, int quantity)
    {
        if (quantity <= 0)
        {
            Remove(line);
            return;
        }

        line.Quantity = quantity;
    }

    public void Remove(CartLine line)
    {
        line.PropertyChanged -= HandleLineChanged;
        Lines.Remove(line);

        if (Lines.Count == 0)
        {
            RestaurantId = null;
            RestaurantName = null;
        }

        Notify();
    }

    public void Clear()
    {
        Clear(notify: true);
    }

    private void Clear(bool notify)
    {
        foreach (var line in Lines)
        {
            line.PropertyChanged -= HandleLineChanged;
        }

        Lines.Clear();
        RestaurantId = null;
        RestaurantName = null;

        if (notify)
        {
            Notify();
        }
    }

    private void HandleLineChanged(object? sender, System.ComponentModel.PropertyChangedEventArgs e)
    {
        if (e.PropertyName is nameof(CartLine.Quantity))
        {
            Notify();
        }
    }

    private void Notify()
    {
        OnPropertyChanged(nameof(IsEmpty));
        OnPropertyChanged(nameof(HasItems));
        OnPropertyChanged(nameof(TotalItems));
        OnPropertyChanged(nameof(Subtotal));
        OnPropertyChanged(nameof(SubtotalText));
        OnPropertyChanged(nameof(ItemCountText));
        OnPropertyChanged(nameof(RestaurantId));
        OnPropertyChanged(nameof(RestaurantName));
        Changed?.Invoke();
    }
}

public static class Palette
{
    private static readonly IBrush[] Brushes =
    [
        new LinearGradientBrush
        {
            StartPoint = new RelativePoint(0, 0, RelativeUnit.Relative),
            EndPoint = new RelativePoint(1, 1, RelativeUnit.Relative),
            GradientStops = { new GradientStop(Color.Parse("#F6B89F"), 0), new GradientStop(Color.Parse("#E5482F"), 1) },
        },
        new LinearGradientBrush
        {
            StartPoint = new RelativePoint(0, 0, RelativeUnit.Relative),
            EndPoint = new RelativePoint(1, 1, RelativeUnit.Relative),
            GradientStops = { new GradientStop(Color.Parse("#FFD27B"), 0), new GradientStop(Color.Parse("#D97706"), 1) },
        },
        new LinearGradientBrush
        {
            StartPoint = new RelativePoint(0, 0, RelativeUnit.Relative),
            EndPoint = new RelativePoint(1, 1, RelativeUnit.Relative),
            GradientStops = { new GradientStop(Color.Parse("#A7E3C6"), 0), new GradientStop(Color.Parse("#1D9A6C"), 1) },
        },
        new LinearGradientBrush
        {
            StartPoint = new RelativePoint(0, 0, RelativeUnit.Relative),
            EndPoint = new RelativePoint(1, 1, RelativeUnit.Relative),
            GradientStops = { new GradientStop(Color.Parse("#C7B8FF"), 0), new GradientStop(Color.Parse("#6D5CE0"), 1) },
        },
    ];

    public static IBrush For(int id) => Brushes[Math.Abs(id) % Brushes.Length];
}
