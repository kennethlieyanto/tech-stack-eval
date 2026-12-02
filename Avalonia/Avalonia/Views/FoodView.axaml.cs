using Avalonia.Controls;
using Avalonia.Interactivity;
using Demo.Avalonia.ViewModels;

namespace Demo.Avalonia.Views;

public partial class FoodView : UserControl
{
    public FoodView()
    {
        InitializeComponent();
    }

    private FoodViewModel? ViewModel => DataContext as FoodViewModel;

    private void OnRestaurantClick(object? sender, RoutedEventArgs e)
    {
        if (sender is Button { DataContext: RestaurantCardViewModel card })
        {
            ViewModel?.OpenRestaurant(card);
        }
    }

    private void OnFilterClick(object? sender, RoutedEventArgs e)
    {
        if (sender is not Button button || button.Tag is not string filter)
        {
            return;
        }

        ViewModel?.SetFilter(filter);
        UpdateFilterClasses();
    }

    private void OnResetClick(object? sender, RoutedEventArgs e)
    {
        ViewModel?.ResetFilters();
        UpdateFilterClasses();
    }

    private void UpdateFilterClasses()
    {
        var filter = ViewModel?.Filter ?? "All";
        if (this.FindControl<StackPanel>("FilterPanel") is { } panel)
        {
            foreach (var child in panel.Children)
            {
                if (child is Button button && button.Tag is string tag)
                {
                    button.Classes.Set("active", tag == filter);
                }
            }
        }
    }
}
