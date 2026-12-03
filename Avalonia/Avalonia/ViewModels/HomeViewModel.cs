using System.Collections.ObjectModel;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;

namespace Demo.Avalonia.ViewModels;

public partial class HomeViewModel : PageViewModelBase
{
    private readonly ShellViewModel _shell;

    public HomeViewModel(ShellViewModel shell)
    {
        _shell = shell;
        IsLoading = true;
        _ = LoadAsync();
    }

    public ObservableCollection<RestaurantCardViewModel> Popular { get; } = [];

    public ObservableCollection<RestaurantCardViewModel> Nearby { get; } = [];

    public IReadOnlyList<ServiceItem> Services => ServiceItem.Default;

    public string Greeting => DateTime.Now.Hour switch
    {
        < 11 => "Good morning",
        < 15 => "Good afternoon",
        < 19 => "Good evening",
        _ => "Good night",
    };

    public bool HasRestaurants => Nearby.Count > 0;

    public string RestaurantCountText => $"{Nearby.Count} places ready to serve you";

    [RelayCommand]
    private async Task RetryAsync() => await LoadAsync();

    public void SelectService(ServiceItem service)
    {
        if (service.IsActive)
        {
            _shell.ShowFood();
            return;
        }

        _shell.ShowToast($"{service.Name} is coming soon to FoodHub.");
    }

    public void OpenRestaurant(RestaurantCardViewModel card) => _shell.OpenRestaurant(card.Restaurant.Id);

    public void OpenFood() => _shell.ShowFood();

    public void ShowNotifications() =>
        _shell.ShowToast("You are all caught up. No new notifications.");

    private async Task LoadAsync()
    {
        IsLoading = true;
        Error = null;

        try
        {
            var restaurants = await _shell.Api.GetRestaurantsAsync();
            var cards = restaurants.Select(item => new RestaurantCardViewModel(item)).ToList();

            Popular.Clear();
            Nearby.Clear();

            foreach (var card in cards.Take(4))
            {
                Popular.Add(card);
            }

            foreach (var card in cards)
            {
                Nearby.Add(card);
            }

            OnPropertyChanged(nameof(HasRestaurants));
            OnPropertyChanged(nameof(RestaurantCountText));
            IsLoading = false;

            await Task.WhenAll(cards.Select(async card =>
            {
                card.Image = await _shell.Images.LoadAsync(card.Restaurant.ImageUrl);
            }));
        }
        catch (Exception ex)
        {
            Error = ex is Demo.ApiClient.ApiException
                ? ex.Message
                : "Could not reach the kitchen. Check Demo.Api and try again.";
        }
        finally
        {
            IsLoading = false;
        }
    }
}
