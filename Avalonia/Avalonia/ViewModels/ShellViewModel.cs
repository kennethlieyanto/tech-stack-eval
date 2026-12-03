using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using Demo.ApiClient;
using Demo.Avalonia.Services;

namespace Demo.Avalonia.ViewModels;

public partial class ShellViewModel : ViewModelBase
{
    private readonly RestaurantApi _api;
    private readonly ImageLoader _images;
    private int _toastVersion;

    [ObservableProperty]
    private ViewModelBase? currentPage;

    [ObservableProperty]
    private string activeTab = "home";

    [ObservableProperty]
    private bool isToastVisible;

    [ObservableProperty]
    private string toastMessage = string.Empty;

    public ShellViewModel(RestaurantApi api, ImageLoader images)
    {
        _api = api;
        _images = images;
        Cart.Changed += HandleCartChanged;
        ShowHome();
    }

    public CartModel Cart { get; } = new();

    public RestaurantApi Api => _api;

    public ImageLoader Images => _images;

    public bool IsHomeTab => ActiveTab == "home";

    public bool IsFoodTab => ActiveTab == "food";

    public bool IsOrdersTab => ActiveTab == "orders";

    public bool IsCartTab => ActiveTab == "cart";

    public bool IsProfileTab => ActiveTab == "profile";

    public bool HasCartItems => Cart.HasItems;

    public string CartCountText => Cart.TotalItems > 9 ? "9+" : Cart.TotalItems.ToString();

    public void ShowHome() => Navigate(new HomeViewModel(this), "home");

    public void ShowFood() => Navigate(new FoodViewModel(this), "food");

    public void ShowCart() => Navigate(new CartViewModel(this), "cart");

    public void ShowCheckout() => Navigate(new CheckoutViewModel(this), "cart");


    public void ShowOrders() => Navigate(new OrdersViewModel(this), "orders");

    public void ShowProfile() => Navigate(new ProfileViewModel(this), "profile");

    public void OpenRestaurant(int restaurantId) =>
        Navigate(new RestaurantViewModel(this, restaurantId), "food");

    public void ShowOrderDetail(int orderId) =>
        Navigate(new OrderDetailViewModel(this, orderId), "orders");

    public void ShowToast(string message)
    {
        ToastMessage = message;
        IsToastVisible = true;
        var version = ++_toastVersion;
        _ = HideToastAsync(version);
    }

    private async Task HideToastAsync(int version)
    {
        await Task.Delay(2600);
        if (version == _toastVersion)
        {
            IsToastVisible = false;
        }
    }

    private void Navigate(ViewModelBase page, string tab)
    {
        CurrentPage = page;
        ActiveTab = tab;
    }

    partial void OnActiveTabChanged(string value)
    {
        OnPropertyChanged(nameof(IsHomeTab));
        OnPropertyChanged(nameof(IsFoodTab));
        OnPropertyChanged(nameof(IsOrdersTab));
        OnPropertyChanged(nameof(IsCartTab));
        OnPropertyChanged(nameof(IsProfileTab));
    }

    private void HandleCartChanged()
    {
        OnPropertyChanged(nameof(HasCartItems));
        OnPropertyChanged(nameof(CartCountText));
    }

    [RelayCommand]
    private void GoHome() => ShowHome();

    [RelayCommand]
    private void GoOrders() => ShowOrders();

    [RelayCommand]
    private void GoCart() => ShowCart();

    [RelayCommand]
    private void GoProfile() => ShowProfile();
}
