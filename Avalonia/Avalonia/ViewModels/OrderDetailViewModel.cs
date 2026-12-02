using System.Collections.ObjectModel;
using Avalonia.Media;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using Demo.ApiClient.Models;
using Demo.Avalonia.Helpers;

namespace Demo.Avalonia.ViewModels;

public sealed class TimelineStep(string label, string hint, bool isDone)
{
    public string Label { get; } = label;

    public string Hint { get; } = hint;

    public bool IsDone { get; } = isDone;

    public string DotText => IsDone ? "✓" : string.Empty;

    public IBrush DotBrush => new SolidColorBrush(Color.Parse(IsDone ? "#1D9A6C" : "#F1E4DA"));
}

public sealed class OrderLineViewModel(OrderItemDto item)
{
    public string SummaryText => $"{item.Quantity} × {item.ItemName}";

    public string LineTotalText => Display.Money(item.LineTotal);
}

public partial class OrderDetailViewModel : PageViewModelBase
{
    private readonly ShellViewModel _shell;

    public OrderDetailViewModel(ShellViewModel shell, int orderId)
    {
        _shell = shell;
        OrderId = orderId;
        IsLoading = true;
        _ = LoadAsync();
    }

    public int OrderId { get; }

    public ObservableCollection<TimelineStep> Steps { get; } = [];

    public ObservableCollection<OrderLineViewModel> Items { get; } = [];

    [ObservableProperty]
    private OrderDto? order;

    public string RestaurantName => Order?.RestaurantName ?? "Order";

    public string OrderNumberText => $"Order #{OrderId}";

    public string CreatedText => Order is null ? string.Empty : Display.OrderDate(Order.CreatedAt);

    public string StatusText => Order is null ? string.Empty : Display.StatusLabel(Order.Status);

    public bool IsCancelled => Order?.Status == "Cancelled";

    public bool HasNotes => !string.IsNullOrWhiteSpace(Order?.Notes);

    public string Notes => Order?.Notes ?? string.Empty;

    public string CustomerName => Order?.CustomerName ?? string.Empty;

    public string TableText => Order?.TableNumber?.ToString() ?? "Takeaway";

    public string TotalText => Order is null ? string.Empty : Display.Money(Order.Total);

    public string ItemCountText => Order is null ? string.Empty : $"{Order.ItemCount} item{(Order.ItemCount == 1 ? string.Empty : "s")}";

    public IBrush StatusBackground => StatusPalette.Background(Order?.Status ?? "Completed");

    public IBrush StatusForeground => StatusPalette.Foreground(Order?.Status ?? "Completed");

    [RelayCommand]
    private async Task RefreshAsync() => await LoadAsync();

    [RelayCommand]
    private void Back() => _shell.ShowOrders();

    [RelayCommand]
    private void OrderAgain() => _shell.ShowFood();

    partial void OnOrderChanged(OrderDto? value)
    {
        OnPropertyChanged(nameof(RestaurantName));
        OnPropertyChanged(nameof(OrderNumberText));
        OnPropertyChanged(nameof(CreatedText));
        OnPropertyChanged(nameof(StatusText));
        OnPropertyChanged(nameof(IsCancelled));
        OnPropertyChanged(nameof(HasNotes));
        OnPropertyChanged(nameof(Notes));
        OnPropertyChanged(nameof(CustomerName));
        OnPropertyChanged(nameof(TableText));
        OnPropertyChanged(nameof(TotalText));
        OnPropertyChanged(nameof(ItemCountText));
        OnPropertyChanged(nameof(StatusBackground));
        OnPropertyChanged(nameof(StatusForeground));

        Items.Clear();
        Steps.Clear();

        if (value is null)
        {
            return;
        }

        foreach (var item in value.Items)
        {
            Items.Add(new OrderLineViewModel(item));
        }

        var statusIndex = value.Status switch
        {
            "Pending" => 0,
            "Preparing" => 1,
            "Ready" => 2,
            "Completed" => 3,
            _ => -1,
        };

        var steps = new (string Label, string Hint)[]
        {
            ("Order placed", "The restaurant has your order."),
            ("Being prepared", "Fresh ingredients, hot pans."),
            ("Ready to serve", "Your food is ready."),
            ("Completed", "Enjoy your meal."),
        };

        for (var index = 0; index < steps.Length; index++)
        {
            Steps.Add(new TimelineStep(steps[index].Label, steps[index].Hint, index <= statusIndex));
        }
    }

    private async Task LoadAsync()
    {
        IsLoading = true;
        Error = null;

        try
        {
            Order = await _shell.Api.GetOrderAsync(OrderId);
            if (Order is null)
            {
                Error = $"Order {OrderId} was not found.";
            }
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
