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

    private void OnNavGridPressed(object? sender, PointerPressedEventArgs e)
    {
        if (DataContext is not ShellViewModel shell || sender is not Grid grid)
        {
            return;
        }

        var position = e.GetPosition(grid);
        var index = Math.Clamp((int)(position.X / (grid.Bounds.Width / 4)), 0, 3);

        switch (index)
        {
            case 0:
                shell.ShowHome();
                break;
            case 1:
                shell.ShowOrders();
                break;
            case 2:
                shell.ShowCart();
                break;
            case 3:
                shell.ShowProfile();
                break;
        }

        e.Handled = true;
    }
}
