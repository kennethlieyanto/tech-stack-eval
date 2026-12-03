using System.Collections.ObjectModel;
using Avalonia.Media;
using Avalonia.Media.Imaging;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using Demo.ApiClient.Models;
using Demo.Avalonia.Helpers;

namespace Demo.Avalonia.ViewModels;

public partial class RestaurantViewModel : PageViewModelBase
{
    private readonly ShellViewModel _shell;
    private readonly List<MenuItemViewModel> _allMenu = [];

    public RestaurantViewModel(ShellViewModel shell, int restaurantId)
    {
        _shell = shell;
        Id = restaurantId;
        IsLoading = true;
        _ = LoadAsync();
    }

    public int Id { get; }

    public CartModel Cart => _shell.Cart;

    public ObservableCollection<CategoryChip> Categories { get; } = [];

    public ObservableCollection<MenuItemViewModel> Menu { get; } = [];
    [ObservableProperty]
    private RestaurantDetailDto? restaurant;

    [ObservableProperty]
    private string selectedCategory = "All";

    [ObservableProperty]
    private Bitmap? heroImage;

    public string Name => Restaurant?.Name ?? "Restaurant";

    public string Description => Restaurant?.Description ?? string.Empty;

    public string Cuisine => Restaurant?.Cuisine ?? string.Empty;

    public string Address => Restaurant?.Address ?? string.Empty;

    public string RatingText => Restaurant is null ? "—" : Display.Rating(Restaurant.Rating);

    public string StatusText => Restaurant is { IsOpen: true } ? "Open now" : "Closed";

    public IBrush StatusBackground => new SolidColorBrush(Color.Parse(Restaurant is { IsOpen: true } ? "#E5F7EF" : "#F1EAE5"));

    public IBrush StatusForeground => new SolidColorBrush(Color.Parse(Restaurant is { IsOpen: true } ? "#12734F" : "#8C7D74"));

    public bool IsClosed => Restaurant is { IsOpen: false };

    public string DeliveryText => Restaurant is null
        ? string.Empty
        : $"{Display.DeliveryEstimate(Restaurant.Id)} · {Display.Distance(Restaurant.Id)}";

    public string MenuCountText => Restaurant is null ? string.Empty : $"{Restaurant.MenuItems.Count} menu items";

    public string Initials => Restaurant is null ? "FH" : Display.Initials(Restaurant.Name);

    public IBrush FallbackBrush => Palette.For(Id);

    public bool HasMenu => Menu.Count > 0;

    [RelayCommand]
    private async Task RetryAsync() => await LoadAsync();

    [RelayCommand]
    private void Back() => _shell.ShowFood();

    [RelayCommand]
    private void OpenCart() => _shell.ShowCart();

    public void SetCategory(string category)
    {
        SelectedCategory = category;
        foreach (var chip in Categories)
        {
            chip.IsSelected = chip.Name == category;
        }
    }

    public void AddItem(MenuItemViewModel item)
    {
        if (Restaurant is null)
        {
            return;
        }

        if (!Restaurant.IsOpen)
        {
            _shell.ShowToast("This restaurant is currently closed.");
            return;
        }

        if (!item.MenuItem.IsAvailable)
        {
            _shell.ShowToast($"{item.Name} is sold out.");
            return;
        }

        if (!Cart.BelongsTo(Restaurant.Id))
        {
            Cart.Clear();
            _shell.ShowToast($"Started a new cart at {Restaurant.Name}.");
        }

        Cart.Add(Restaurant, item.MenuItem);
        _shell.ShowToast($"{item.Name} added to cart.");
    }

    partial void OnRestaurantChanged(RestaurantDetailDto? value)
    {
        OnPropertyChanged(nameof(Name));
        OnPropertyChanged(nameof(Description));
        OnPropertyChanged(nameof(Cuisine));
        OnPropertyChanged(nameof(Address));
        OnPropertyChanged(nameof(RatingText));
        OnPropertyChanged(nameof(StatusText));
        OnPropertyChanged(nameof(StatusBackground));
        OnPropertyChanged(nameof(StatusForeground));
        OnPropertyChanged(nameof(IsClosed));
        OnPropertyChanged(nameof(DeliveryText));
        OnPropertyChanged(nameof(MenuCountText));
        OnPropertyChanged(nameof(Initials));
    }

    partial void OnSelectedCategoryChanged(string value) => ApplyCategory();
    private void ApplyCategory()
    {
        Menu.Clear();

        foreach (var item in SelectedCategory == "All"
                     ? _allMenu
                     : _allMenu.Where(item => item.MenuItem.Category == SelectedCategory))
        {
            Menu.Add(item);
        }

        OnPropertyChanged(nameof(HasMenu));
    }

    private async Task LoadAsync()
    {
        IsLoading = true;
        Error = null;

        try
        {
            var restaurant = await _shell.Api.GetRestaurantAsync(Id);
            if (restaurant is null)
            {
                Error = $"Restaurant {Id} was not found.";
                return;
            }

            Restaurant = restaurant;
            SelectedCategory = "All";

            Categories.Clear();
            Categories.Add(new CategoryChip("All", isSelected: true));
            foreach (var category in restaurant.MenuItems
                         .Select(item => item.Category)
                         .Distinct()
                         .OrderBy(item => item))
            {
                Categories.Add(new CategoryChip(category, isSelected: false));
            }

            _allMenu.Clear();
            _allMenu.AddRange(restaurant.MenuItems.Select(item => new MenuItemViewModel(item)
            {
                IsBlocked = !restaurant.IsOpen,
            }));
            ApplyCategory();
            IsLoading = false;

            await Task.WhenAll(_allMenu.Select(async item =>
            {
                item.Image = await _shell.Images.LoadAsync(item.MenuItem.ImageUrl);
            }));

            HeroImage = await _shell.Images.LoadAsync(restaurant.ImageUrl);
        }
        catch (Exception ex) when (ex is HttpRequestException or Demo.ApiClient.ApiException or TaskCanceledException)
        {
            Error = ex is Demo.ApiClient.ApiException
                ? ex.Message
                : "Check that Demo.Api is running on port 5231.";
        }
        finally
        {
            IsLoading = false;
        }
    }
}
