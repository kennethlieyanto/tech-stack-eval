using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using Demo.ApiClient.Models;

namespace Demo.Avalonia.ViewModels;

public partial class CheckoutViewModel : ViewModelBase
{
    private readonly ShellViewModel _shell;

    public CheckoutViewModel(ShellViewModel shell)
    {
        _shell = shell;
    }

    public CartModel Cart => _shell.Cart;

    [ObservableProperty]
    private string customerName = "FoodHub Guest";

    [ObservableProperty]
    private string tableNumberText = string.Empty;

    [ObservableProperty]
    private string? notes;

    [ObservableProperty]
    private bool isPlacing;

    [ObservableProperty]
    private string? error;

    [ObservableProperty]
    private bool nameError;

    public bool CanPlace => !IsPlacing && Cart.HasItems;

    public string PlaceOrderText => IsPlacing
        ? "Placing your order..."
        : $"Place order · {Cart.SubtotalText}";

    public bool HasError => !string.IsNullOrWhiteSpace(Error);

    [RelayCommand]
    private void Back() => _shell.ShowCart();

    [RelayCommand]
    private void Browse() => _shell.ShowFood();

    [RelayCommand]
    private async Task PlaceOrderAsync()
    {
        if (Cart.IsEmpty || Cart.RestaurantId is null)
        {
            Error = "Your cart is empty.";
            return;
        }

        if (string.IsNullOrWhiteSpace(CustomerName))
        {
            NameError = true;
            return;
        }

        NameError = false;
        Error = null;
        IsPlacing = true;

        try
        {
            var order = await _shell.Api.CreateOrderAsync(new CreateOrderRequest(
                Cart.RestaurantId.Value,
                CustomerName.Trim(),
                int.TryParse(TableNumberText, out var table) ? table : null,
                string.IsNullOrWhiteSpace(Notes) ? null : Notes.Trim(),
                Cart.Lines.Select(line => new CreateOrderItemRequest(line.MenuItem.Id, line.Quantity)).ToList()));

            Cart.Clear();
            _shell.ShowToast("Order placed. The kitchen has been notified.");
            _shell.ShowOrderDetail(order.Id);
        }
        catch (Exception ex) when (ex is HttpRequestException or Demo.ApiClient.ApiException or TaskCanceledException)
        {
            Error = ex is Demo.ApiClient.ApiException
                ? ex.Message
                : "Could not reach the kitchen. Check the API and try again.";
        }
        finally
        {
            IsPlacing = false;
        }
    }

    partial void OnIsPlacingChanged(bool value)
    {
        OnPropertyChanged(nameof(CanPlace));
        OnPropertyChanged(nameof(PlaceOrderText));
    }

    partial void OnErrorChanged(string? value) => OnPropertyChanged(nameof(HasError));

    partial void OnCustomerNameChanged(string value)
    {
        if (!string.IsNullOrWhiteSpace(value))
        {
            NameError = false;
        }
    }
}
