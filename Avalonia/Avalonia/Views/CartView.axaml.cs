using Avalonia.Controls;
using Avalonia.Interactivity;
using Demo.Avalonia.ViewModels;

namespace Demo.Avalonia.Views;

public partial class CartView : UserControl
{
    public CartView()
    {
        InitializeComponent();
    }

    private CartViewModel? ViewModel => DataContext as CartViewModel;

    private void OnPlusClick(object? sender, RoutedEventArgs e)
    {
        if (sender is Button { DataContext: CartLine line })
        {
            ViewModel?.Increment(line);
        }
    }

    private void OnMinusClick(object? sender, RoutedEventArgs e)
    {
        if (sender is Button { DataContext: CartLine line })
        {
            ViewModel?.Decrement(line);
        }
    }

    private void OnRemoveClick(object? sender, RoutedEventArgs e)
    {
        if (sender is Button { DataContext: CartLine line })
        {
            ViewModel?.Remove(line);
        }
    }
}
