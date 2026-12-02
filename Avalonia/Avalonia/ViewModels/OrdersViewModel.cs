using System.Collections.ObjectModel;
using Avalonia.Media;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;
using Demo.ApiClient.Models;
using Demo.Avalonia.Helpers;

namespace Demo.Avalonia.ViewModels;

public sealed class OrderCardViewModel(OrderDto order)
{
    public OrderDto Order { get; } = order;

    public string RestaurantName => Order.RestaurantName;

    public string OrderIdText => $"Order #{Order.Id} · {Display.RelativeTime(Order.CreatedAt)}";

    public string StatusText => Display.StatusLabel(Order.Status);

    public IBrush StatusBackground => StatusPalette.Background(Order.Status);

    public IBrush StatusForeground => StatusPalette.Foreground(Order.Status);

    public string ItemSummary
    {
        get
        {
            var items = Order.Items.Select(item => $"{item.Quantity}× {item.ItemName}").ToList();
            if (items.Count == 0)
            {
                return "No items";
            }

            var summary = string.Join(", ", items.Take(3));
            return items.Count > 3 ? $"{summary} +{items.Count - 3} more" : summary;
        }
    }

    public string CountText => $"{Order.ItemCount} item{(Order.ItemCount == 1 ? string.Empty : "s")}";

    public string TotalText => Display.Money(Order.Total);
}

public static class StatusPalette
{
    public static IBrush Background(string status) => new SolidColorBrush(Color.Parse(status switch
    {
        "Pending" => "#FFF5DC",
        "Preparing" => "#E8F0FF",
        "Ready" => "#E5F7EF",
        "Completed" => "#F1EAE5",
        "Cancelled" => "#FFE7E7",
        _ => "#F1EAE5",
    }));

    public static IBrush Foreground(string status) => new SolidColorBrush(Color.Parse(status switch
    {
        "Pending" => "#8A5C00",
        "Preparing" => "#2858B8",
        "Ready" => "#12734F",
        "Completed" => "#6B6560",
        "Cancelled" => "#A52A2A",
        _ => "#6B6560",
    }));
}

public partial class OrdersViewModel : PageViewModelBase
{
    private readonly ShellViewModel _shell;
    private readonly List<OrderCardViewModel> _all = [];

    public OrdersViewModel(ShellViewModel shell)
    {
        _shell = shell;
        IsLoading = true;
        _ = LoadAsync();
    }

    public ObservableCollection<OrderCardViewModel> Orders { get; } = [];

    public IReadOnlyList<string> Filters { get; } = ["All", "Active", "Past"];

    [ObservableProperty]
    private string filter = "All";

    public bool HasOrders => Orders.Count > 0;

    public bool ShowEmpty => !IsLoading && Error is null && !HasOrders;

    public string EmptyText => Filter == "All"
        ? "Your FoodHub orders will appear here once you place one."
        : "Nothing in this list right now.";

    [RelayCommand]
    private async Task RefreshAsync() => await LoadAsync();

    [RelayCommand]
    private void Browse() => _shell.ShowFood();

    public void SetFilter(string value) => Filter = value;

    public void OpenOrder(OrderCardViewModel card) => _shell.ShowOrderDetail(card.Order.Id);

    partial void OnFilterChanged(string value)
    {
        ApplyFilter();
        OnPropertyChanged(nameof(EmptyText));
    }

    private void ApplyFilter()
    {
        Orders.Clear();
        var items = Filter switch
        {
            "Active" => _all.Where(order => order.Order.Status is "Pending" or "Preparing" or "Ready"),
            "Past" => _all.Where(order => order.Order.Status is "Completed" or "Cancelled"),
            _ => _all.AsEnumerable(),
        };

        foreach (var item in items)
        {
            Orders.Add(item);
        }

        OnPropertyChanged(nameof(HasOrders));
        OnPropertyChanged(nameof(ShowEmpty));
    }

    private async Task LoadAsync()
    {
        IsLoading = true;
        Error = null;

        try
        {
            var orders = await _shell.Api.GetOrdersAsync();
            _all.Clear();
            _all.AddRange(orders.OrderByDescending(order => order.CreatedAt).Select(order => new OrderCardViewModel(order)));
            ApplyFilter();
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
            OnPropertyChanged(nameof(ShowEmpty));
        }
    }
}
