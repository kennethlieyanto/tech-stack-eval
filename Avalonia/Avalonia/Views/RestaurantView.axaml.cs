using Avalonia;
using Avalonia.Controls;
using Avalonia.Input;
using Demo.Avalonia.ViewModels;

namespace Demo.Avalonia.Views;

public partial class RestaurantView : UserControl
{
    public RestaurantView()
    {
        InitializeComponent();
        SizeChanged += (_, e) => UpdateResponsive(e.NewSize.Width);
        AttachedToVisualTree += (_, _) => global::Avalonia.Threading.Dispatcher.UIThread.Post(() => UpdateResponsive(Bounds.Width));
    }

    private void UpdateResponsive(double width)
    {
        if (this.FindControl<Grid>("PageRoot") is not { } page ||
            this.FindControl<ScrollViewer>("MainScroll") is not { } main ||
            this.FindControl<ScrollViewer>("CartScroll") is not { } cart)
        {
            return;
        }

        var narrow = width < 1000;
        page.ColumnDefinitions = narrow
            ? new ColumnDefinitions { new ColumnDefinition(1, GridUnitType.Star) }
            : new ColumnDefinitions { new ColumnDefinition(1, GridUnitType.Star), new ColumnDefinition(340, GridUnitType.Pixel) };
        Grid.SetColumn(cart, narrow ? 0 : 1);
        page.Margin = narrow ? new Thickness(18, 18, 18, 0) : new Thickness(32, 24, 32, 0);
        main.Margin = narrow ? new Thickness(0) : new Thickness(0, 0, 28, 0);
        cart.IsVisible = !narrow;
    }

    private RestaurantViewModel? ViewModel => DataContext as RestaurantViewModel;

    private void OnCategoryPressed(object? sender, PointerPressedEventArgs e)
    {
        if (sender is Border { DataContext: CategoryChip chip })
        {
            ViewModel?.SetCategory(chip.Name);
            e.Handled = true;
        }
    }

    private void OnMenuCardTapped(object? sender, TappedEventArgs e)
    {
        if (sender is Border { DataContext: MenuItemViewModel item })
        {
            ViewModel?.AddItem(item);
            e.Handled = true;
        }
    }

}
