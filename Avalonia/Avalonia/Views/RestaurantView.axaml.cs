using Avalonia.Controls;
using Avalonia.Input;
using Demo.Avalonia.ViewModels;

namespace Demo.Avalonia.Views;

public partial class RestaurantView : UserControl
{
    public RestaurantView()
    {
        InitializeComponent();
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
