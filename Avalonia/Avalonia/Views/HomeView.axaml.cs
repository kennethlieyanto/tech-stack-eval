using Avalonia.Controls;
using Avalonia.Interactivity;
using Demo.Avalonia.ViewModels;

namespace Demo.Avalonia.Views;

public partial class HomeView : UserControl
{
    public HomeView()
    {
        InitializeComponent();
    }

    private HomeViewModel? ViewModel => DataContext as HomeViewModel;

    private void OnServiceClick(object? sender, RoutedEventArgs e)
    {
        if (sender is Button { DataContext: ServiceItem service })
        {
            ViewModel?.SelectService(service);
        }
    }

    private void OnRestaurantClick(object? sender, RoutedEventArgs e)
    {
        if (sender is Button { DataContext: RestaurantCardViewModel card })
        {
            ViewModel?.OpenRestaurant(card);
        }
    }

    private void OnSearchClick(object? sender, RoutedEventArgs e) => ViewModel?.OpenFood();

    private void OnSeeAllClick(object? sender, RoutedEventArgs e) => ViewModel?.OpenFood();

    private void OnAvatarClick(object? sender, RoutedEventArgs e) => ViewModel?.ShowNotifications();
}
