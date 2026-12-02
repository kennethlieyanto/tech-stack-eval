using System.Globalization;

namespace Demo.App.Shared.Helpers;

public static class Display
{
    private static readonly CultureInfo Usd = CultureInfo.GetCultureInfo("en-US");

    public static string Money(decimal value) => value.ToString("C2", Usd);

    public static string Rating(double value) => value.ToString("0.0", CultureInfo.InvariantCulture);

    public static string RelativeTime(DateTime value)
    {
        var utc = value.Kind switch
        {
            DateTimeKind.Utc => value,
            DateTimeKind.Local => value.ToUniversalTime(),
            _ => DateTime.SpecifyKind(value, DateTimeKind.Utc),
        };

        var elapsed = DateTime.UtcNow - utc;
        if (elapsed < TimeSpan.FromMinutes(1))
        {
            return "Just now";
        }

        if (elapsed < TimeSpan.FromHours(1))
        {
            return $"{Math.Max(1, (int)elapsed.TotalMinutes)} min ago";
        }

        if (elapsed < TimeSpan.FromDays(1))
        {
            return $"{Math.Max(1, (int)elapsed.TotalHours)} hr ago";
        }

        return utc.ToLocalTime().ToString("dd MMM, HH:mm", Usd);
    }

    public static string OrderDate(DateTime value)
    {
        var local = value.Kind == DateTimeKind.Utc ? value.ToLocalTime() : value;
        return local.ToString("dd MMM yyyy · HH:mm", Usd);
    }

    public static string Initials(string name)
    {
        var parts = name.Split(' ', StringSplitOptions.RemoveEmptyEntries);
        return parts.Length switch
        {
            0 => "FH",
            1 => parts[0][..Math.Min(2, parts[0].Length)].ToUpperInvariant(),
            _ => string.Concat(parts[0][0], parts[^1][0]).ToUpperInvariant(),
        };
    }

    public static string DeliveryEstimate(int id) => $"{18 + id % 4 * 5}–{28 + id % 4 * 5} min";

    public static string Distance(int id) => $"{0.6 + id % 5 * 0.4:0.0} km";

    public static string StatusLabel(string status) => status switch
    {
        "Pending" => "Waiting for restaurant",
        "Preparing" => "Being prepared",
        "Ready" => "Ready to serve",
        "Completed" => "Completed",
        "Cancelled" => "Cancelled",
        _ => status,
    };
}
