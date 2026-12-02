using Microsoft.Extensions.DependencyInjection;
using MudBlazor;
using MudBlazor.Services;

namespace Demo.App.Shared.Theme;

public static class FoodHubServiceCollectionExtensions
{
    public static IServiceCollection AddFoodHubMud(this IServiceCollection services) =>
        services.AddMudServices(config =>
        {
            config.SnackbarConfiguration.PositionClass = Defaults.Classes.Position.TopCenter;
            config.SnackbarConfiguration.ShowCloseIcon = true;
            config.SnackbarConfiguration.VisibleStateDuration = 2200;
            config.SnackbarConfiguration.ClearAfterNavigation = true;
            config.SnackbarConfiguration.PreventDuplicates = true;
            config.SnackbarConfiguration.MaxDisplayedSnackbars = 1;
        });
}
