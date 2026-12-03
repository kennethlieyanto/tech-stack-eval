using Avalonia.Controls;
using Avalonia.Input;
using Demo.Avalonia.ViewModels;

namespace Demo.Avalonia.Views;

public partial class MainView : UserControl
{
    public MainView()
    {
        InitializeComponent();
    }

    private void OnNavPressed(object? sender, PointerPressedEventArgs e)
    {
        if (DataContext is not ShellViewModel shell ||
            sender is not Border { Tag: string tab })
        {
            return;
        }

        switch (tab)
        {
            case "home":
                shell.ShowHome();
                break;
            case "food":
                shell.ShowFood();
                break;
            case "orders":
                shell.ShowOrders();
                break;
            case "cart":
                shell.ShowCart();
                break;
            case "profile":
                shell.ShowProfile();
                break;
        }

        e.Handled = true;
    }
}
