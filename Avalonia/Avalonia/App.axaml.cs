using System;
using Avalonia;
using Avalonia.Controls.ApplicationLifetimes;
using Avalonia.Markup.Xaml;
using Demo.ApiClient;
using Demo.Avalonia.Services;
using Demo.Avalonia.ViewModels;
using Demo.Avalonia.Views;

namespace Demo.Avalonia;

public partial class App : Application
{
    public override void Initialize()
    {
        AvaloniaXamlLoader.Load(this);
#if DEBUG
        this.AttachDeveloperTools();
#endif
    }

    public override void OnFrameworkInitializationCompleted()
    {
        var http = new HttpClient { BaseAddress = new Uri(ApiConfig.BaseUrl) };
        var shell = new ShellViewModel(new RestaurantApi(http), new ImageLoader(http));

        if (ApplicationLifetime is IClassicDesktopStyleApplicationLifetime desktop)
        {
            desktop.MainWindow = new MainWindow { DataContext = shell };
        }
        else if (ApplicationLifetime is IActivityApplicationLifetime activity)
        {
            activity.MainViewFactory = () => new MainView { DataContext = shell };
        }
        else if (ApplicationLifetime is ISingleViewApplicationLifetime singleView)
        {
            singleView.MainView = new MainView { DataContext = shell };
        }

        base.OnFrameworkInitializationCompleted();
    }
}
