using Avalonia.Controls;
using Avalonia.Interactivity;
using Demo.Avalonia.ViewModels;

namespace Demo.Avalonia.Views;

public partial class OrdersView : UserControl
{
    public OrdersView()
    {
        InitializeComponent();
    }

    private OrdersViewModel? ViewModel => DataContext as OrdersViewModel;

    private void OnOrderClick(object? sender, RoutedEventArgs e)
    {
        if (sender is Button { DataContext: OrderCardViewModel card })
        {
            ViewModel?.OpenOrder(card);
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

    private void OnBrowseClick(object? sender, RoutedEventArgs e) => ViewModel?.BrowseCommand.Execute(null);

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
