using CommunityToolkit.Mvvm.Input;

namespace Demo.Avalonia.ViewModels;

public partial class CartViewModel(ShellViewModel shell) : ViewModelBase
{
    public CartModel Cart => shell.Cart;

    [RelayCommand]
    private void Back() => shell.ShowFood();

    [RelayCommand]
    private void Browse() => shell.ShowFood();

    [RelayCommand]
    private void Checkout() => shell.ShowCheckout();

    [RelayCommand]
    private void Clear() => Cart.Clear();

    public void Increment(CartLine line) => Cart.SetQuantity(line, line.Quantity + 1);

    public void Decrement(CartLine line) => Cart.SetQuantity(line, line.Quantity - 1);

    public void Remove(CartLine line) => Cart.Remove(line);
}
