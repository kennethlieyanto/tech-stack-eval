using Avalonia.Media;
using Avalonia.Media.Imaging;
using CommunityToolkit.Mvvm.ComponentModel;
using Demo.ApiClient.Models;
using Demo.Avalonia.Helpers;

namespace Demo.Avalonia.ViewModels;

public partial class RestaurantCardViewModel(RestaurantDto restaurant) : ObservableObject
{
    public RestaurantDto Restaurant { get; } = restaurant;

    [ObservableProperty]
    private Bitmap? image;

    public string Initials => Display.Initials(Restaurant.Name);

    public string Name => Restaurant.Name;

    public string Meta => $"{Restaurant.Cuisine} · {Display.DeliveryEstimate(Restaurant.Id)}";

    public string RatingText => $"★ {Display.Rating(Restaurant.Rating)}";

    public string DistanceText => Display.Distance(Restaurant.Id);

    public string StatusText => Restaurant.IsOpen ? "Open" : "Closed";

    public IBrush StatusBackground => new SolidColorBrush(Color.Parse(Restaurant.IsOpen ? "#E5F7EF" : "#F1EAE5"));

    public IBrush StatusForeground => new SolidColorBrush(Color.Parse(Restaurant.IsOpen ? "#12734F" : "#8C7D74"));

    public IBrush FallbackBrush => Palette.For(Restaurant.Id);
}

public partial class MenuItemViewModel(MenuItemDto menuItem) : ObservableObject
{    public MenuItemDto MenuItem { get; } = menuItem;

    [ObservableProperty]
    private Bitmap? image;

    public string Initials => Display.Initials(MenuItem.Name);

    public string Name => MenuItem.Name;

    public string Description => MenuItem.Description ?? string.Empty;

    public string PriceText => Display.Money(MenuItem.Price);

    public bool IsBlocked { get; set; }

    public bool CanOrder => MenuItem.IsAvailable && !IsBlocked;

    public string UnavailableText => !MenuItem.IsAvailable ? "Sold out" : IsBlocked ? "Closed" : string.Empty;

    public IBrush FallbackBrush => Palette.For(MenuItem.Id);
}

public partial class CategoryChip(string name, bool isSelected) : ObservableObject
{
    public string Name { get; } = name;

    [ObservableProperty]
    private bool isSelected = isSelected;

    public IBrush BackgroundBrush => new SolidColorBrush(Color.Parse(IsSelected ? "#E5482F" : "#FFFFFF"));

    public IBrush ForegroundBrush => new SolidColorBrush(Color.Parse(IsSelected ? "#FFFFFF" : "#6B6560"));

    public IBrush BorderBrush => new SolidColorBrush(Color.Parse(IsSelected ? "#E5482F" : "#F1E4DA"));

    partial void OnIsSelectedChanged(bool value)
    {
        OnPropertyChanged(nameof(BackgroundBrush));
        OnPropertyChanged(nameof(ForegroundBrush));
        OnPropertyChanged(nameof(BorderBrush));
    }
}
