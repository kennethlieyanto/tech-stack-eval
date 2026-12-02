using MudBlazor;
using MudBlazor.Utilities;

namespace Demo.App.Shared.Theme;

public static class FoodHubTheme
{
    private static readonly string[] Font = ["Plus Jakarta Sans", "Roboto", "sans-serif"];

    public static MudTheme Theme { get; } = new()
    {
        PaletteLight = new PaletteLight
        {
            Primary = new MudColor("#E5482F"),
            PrimaryContrastText = new MudColor("#FFFFFF"),
            Secondary = new MudColor("#FFB020"),
            SecondaryContrastText = new MudColor("#3A2600"),
            Tertiary = new MudColor("#1D9A6C"),
            Background = new MudColor("#FFF8F3"),
            Surface = new MudColor("#FFFFFF"),
            AppbarBackground = new MudColor("#E5482F"),
            AppbarText = new MudColor("#FFFFFF"),
            DrawerBackground = new MudColor("#FFFFFF"),
            DrawerText = new MudColor("#1E1B18"),
            TextPrimary = new MudColor("#1E1B18"),
            TextSecondary = new MudColor("#6B6560"),
            ActionDefault = new MudColor("#6B6560"),
            ActionDisabled = new MudColor("#B9AEA6"),
            Divider = new MudColor("#F0E4DC"),
            DividerLight = new MudColor("#F7EFEA"),
            Success = new MudColor("#1D9A6C"),
            Warning = new MudColor("#F2A33A"),
            Error = new MudColor("#D64545"),
            Info = new MudColor("#3578E5"),
            HoverOpacity = 0.06,
        },
        Typography = new Typography
        {
            Default = new DefaultTypography { FontFamily = Font },
            H1 = new H1Typography { FontFamily = Font, FontWeight = "800" },
            H2 = new H2Typography { FontFamily = Font, FontWeight = "800" },
            H3 = new H3Typography { FontFamily = Font, FontWeight = "700", FontSize = "1.9rem" },
            H4 = new H4Typography { FontFamily = Font, FontWeight = "700", FontSize = "1.6rem" },
            H5 = new H5Typography { FontFamily = Font, FontWeight = "700", FontSize = "1.25rem" },
            H6 = new H6Typography { FontFamily = Font, FontWeight = "700", FontSize = "1.05rem" },
            Subtitle1 = new Subtitle1Typography { FontFamily = Font, FontWeight = "600" },
            Subtitle2 = new Subtitle2Typography { FontFamily = Font, FontWeight = "600", FontSize = "0.9rem" },
            Body1 = new Body1Typography { FontFamily = Font, FontSize = "0.95rem" },
            Body2 = new Body2Typography { FontFamily = Font, FontSize = "0.85rem" },
            Button = new ButtonTypography { FontFamily = Font, FontWeight = "700", FontSize = "0.85rem", TextTransform = "none" },
            Caption = new CaptionTypography { FontFamily = Font, FontSize = "0.75rem" },
            Overline = new OverlineTypography { FontFamily = Font, FontWeight = "700", FontSize = "0.7rem", TextTransform = "uppercase" },
        },
        LayoutProperties = new LayoutProperties
        {
            DefaultBorderRadius = "16px",
        },
    };
}
