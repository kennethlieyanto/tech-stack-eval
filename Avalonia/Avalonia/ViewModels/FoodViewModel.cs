using System.Collections.ObjectModel;
using CommunityToolkit.Mvvm.ComponentModel;
using CommunityToolkit.Mvvm.Input;

namespace Demo.Avalonia.ViewModels;

public partial class FoodViewModel : PageViewModelBase
{
    private readonly ShellViewModel _shell;
    private readonly List<RestaurantCardViewModel> _all = [];

    public FoodViewModel(ShellViewModel shell)
    {
        _shell = shell;
        IsLoading = true;
        _ = LoadAsync();
    }

    public ObservableCollection<RestaurantCardViewModel> Restaurants { get; } = [];

    public IReadOnlyList<string> Filters { get; } = ["All", "Open now", "Top rated"];

    [ObservableProperty]
    private string search = string.Empty;

    [ObservableProperty]
    private string filter = "All";

    public bool HasResults => Restaurants.Count > 0;

    public string ResultTitle => Filter switch
    {
        "Open now" => "Open right now",
        "Top rated" => "Top rated near you",
        _ => "All restaurants",
    };

    public string ResultCountText =>
        $"{Restaurants.Count} restaurant{(Restaurants.Count == 1 ? string.Empty : "s")}";

    [RelayCommand]
    private async Task RetryAsync() => await LoadAsync();

    [RelayCommand]
    private void Back() => _shell.ShowHome();

    public void SetFilter(string value) => Filter = value;

    public void ResetFilters()
    {
        Search = string.Empty;
        Filter = "All";
    }

    public void OpenRestaurant(RestaurantCardViewModel card) => _shell.OpenRestaurant(card.Restaurant.Id);

    partial void OnSearchChanged(string value) => ApplyFilter();

    partial void OnFilterChanged(string value)
    {
        ApplyFilter();
        OnPropertyChanged(nameof(ResultTitle));
    }

    private void ApplyFilter()
    {
        IEnumerable<RestaurantCardViewModel> items = _all;

        if (!string.IsNullOrWhiteSpace(Search))
        {
            var term = Search.Trim();
            items = items.Where(item =>
                item.Restaurant.Name.Contains(term, StringComparison.OrdinalIgnoreCase) ||
                item.Restaurant.Cuisine.Contains(term, StringComparison.OrdinalIgnoreCase) ||
                (item.Restaurant.Description?.Contains(term, StringComparison.OrdinalIgnoreCase) ?? false));
        }

        items = Filter switch
        {
            "Open now" => items.Where(item => item.Restaurant.IsOpen),
            "Top rated" => items.Where(item => item.Restaurant.Rating >= 4.7)
                .OrderByDescending(item => item.Restaurant.Rating),
            _ => items,
        };

        Restaurants.Clear();
        foreach (var item in items)
        {
            Restaurants.Add(item);
        }

        OnPropertyChanged(nameof(HasResults));
        OnPropertyChanged(nameof(ResultCountText));
    }

    private async Task LoadAsync()
    {
        IsLoading = true;
        Error = null;

        try
        {
            var restaurants = await _shell.Api.GetRestaurantsAsync();
            _all.Clear();
            _all.AddRange(restaurants.Select(item => new RestaurantCardViewModel(item)));
            ApplyFilter();
            IsLoading = false;

            await Task.WhenAll(_all.Select(async card =>
            {
                card.Image = await _shell.Images.LoadAsync(card.Restaurant.ImageUrl);
            }));
        }
        catch (Exception ex) when (ex is HttpRequestException or Demo.ApiClient.ApiException or TaskCanceledException)
        {
            Error = ex is Demo.ApiClient.ApiException
                ? ex.Message
                : "Check that Demo.Api is running on port 5231.";
        }
        finally
        {
            IsLoading = false;
        }
    }
}
