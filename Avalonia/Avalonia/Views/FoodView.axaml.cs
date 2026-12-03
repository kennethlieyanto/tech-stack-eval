using Avalonia;
using Avalonia.Controls;
using Avalonia.Interactivity;
using Demo.Avalonia.ViewModels;

namespace Demo.Avalonia.Views;

public partial class FoodView : UserControl
{
    public FoodView()
    {
        InitializeComponent();
        SizeChanged += (_, e) => UpdateResponsive(e.NewSize.Width);
        AttachedToVisualTree += (_, _) => global::Avalonia.Threading.Dispatcher.UIThread.Post(() => UpdateResponsive(Bounds.Width));
    }

    private void UpdateResponsive(double width)
    {
        if (this.FindControl<Grid>("PageRoot") is not { } page ||
            this.FindControl<Grid>("HeaderGrid") is not { } header ||
            this.FindControl<TextBox>("SearchBox") is not { } search)
        {
            return;
        }

        var narrow = width < 760;
        page.Margin = narrow ? new Thickness(18, 18, 18, 32) : new Thickness(32, 28, 32, 40);

        if (narrow)
        {
            header.ColumnDefinitions = new ColumnDefinitions { new ColumnDefinition(1, GridUnitType.Star) };
            header.RowDefinitions = new RowDefinitions { new RowDefinition(GridLength.Auto), new RowDefinition(GridLength.Auto) };
            Grid.SetColumn(search, 0);
            Grid.SetRow(search, 1);
            search.Width = double.NaN;
            search.HorizontalAlignment = global::Avalonia.Layout.HorizontalAlignment.Stretch;
            search.Margin = new Thickness(0, 14, 0, 0);
        }
        else
        {
            header.ColumnDefinitions = new ColumnDefinitions { new ColumnDefinition(1, GridUnitType.Star), new ColumnDefinition(GridLength.Auto) };
            header.RowDefinitions = new RowDefinitions { new RowDefinition(GridLength.Auto) };
            Grid.SetColumn(search, 1);
            Grid.SetRow(search, 0);
            search.Width = 380;
            search.HorizontalAlignment = global::Avalonia.Layout.HorizontalAlignment.Stretch;
            search.Margin = new Thickness(0);
        }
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
