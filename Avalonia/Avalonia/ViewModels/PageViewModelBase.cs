using CommunityToolkit.Mvvm.ComponentModel;

namespace Demo.Avalonia.ViewModels;

public abstract partial class PageViewModelBase : ViewModelBase
{
    [ObservableProperty]
    private bool isLoading;

    [ObservableProperty]
    private string? error;

    public bool ShowContent => !IsLoading && Error is null;

    public bool ShowLoading => IsLoading && Error is null;

    public bool HasError => !string.IsNullOrWhiteSpace(Error);

    partial void OnIsLoadingChanged(bool value)
    {
        OnPropertyChanged(nameof(ShowContent));
        OnPropertyChanged(nameof(ShowLoading));
    }

    partial void OnErrorChanged(string? value)
    {
        OnPropertyChanged(nameof(ShowContent));
        OnPropertyChanged(nameof(HasError));
    }
}
