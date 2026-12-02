using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;

namespace Demo.Avalonia.ViewModels;

public partial class ProfileViewModel : ViewModelBase
{
    private readonly ShellViewModel _shell;

    public ProfileViewModel(ShellViewModel shell)
    {
        _shell = shell;
        _ = LoadAsync();
    }

    [ObservableProperty]
    private string orderCountText = "—";

    [RelayCommand]
    private void OpenOrders() => _shell.ShowOrders();

    [RelayCommand]
    private void BrowseFood() => _shell.ShowFood();

    [RelayCommand]
    private void ComingSoon(string? feature) =>
        _shell.ShowToast($"{feature ?? "This feature"} is coming soon.");

    private async Task LoadAsync()
    {
        try
        {
            var orders = await _shell.Api.GetOrdersAsync();
            OrderCountText = orders.Count.ToString();
        }
        catch
        {
            OrderCountText = "—";
        }
    }
}
