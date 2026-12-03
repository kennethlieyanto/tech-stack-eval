using Avalonia;
using Avalonia.Controls;
using Avalonia.Interactivity;
using Demo.Avalonia.ViewModels;

namespace Demo.Avalonia.Views;

public partial class HomeView : UserControl
{
    public HomeView()
    {
        InitializeComponent();
        SizeChanged += (_, e) => UpdateResponsive(e.NewSize.Width);
        AttachedToVisualTree += (_, _) => global::Avalonia.Threading.Dispatcher.UIThread.Post(() => UpdateResponsive(Bounds.Width));
    }

    private void UpdateResponsive(double width)
    {
        if (this.FindControl<Grid>("PageRoot") is not { } page ||
            this.FindControl<Border>("HeroCard") is not { } hero ||
            this.FindControl<Grid>("HeroGrid") is not { } heroGrid ||
            this.FindControl<Border>("OfferCard") is not { } offer ||
            this.FindControl<Button>("SearchButton") is not { } searchButton ||
            this.FindControl<Border>("SearchBox") is not { } searchBox ||
            this.FindControl<TextBlock>("GreetingText") is not { } greeting)
        {
            return;
        }

        var narrow = width < 1000;
        page.Margin = narrow ? new Thickness(18, 18, 18, 32) : new Thickness(32, 28, 32, 40);
        hero.Padding = narrow ? new Thickness(24) : new Thickness(34);
        heroGrid.ColumnDefinitions = narrow
            ? new ColumnDefinitions { new ColumnDefinition(1, GridUnitType.Star) }
            : new ColumnDefinitions { new ColumnDefinition(1.5, GridUnitType.Star), new ColumnDefinition(1, GridUnitType.Star) };
        Grid.SetColumn(offer, narrow ? 0 : 1);
        offer.IsVisible = !narrow;
        searchButton.HorizontalAlignment = narrow ? global::Avalonia.Layout.HorizontalAlignment.Stretch : global::Avalonia.Layout.HorizontalAlignment.Left;
        searchBox.Width = narrow ? double.NaN : 500;
        greeting.FontSize = narrow ? 34 : 42;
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
