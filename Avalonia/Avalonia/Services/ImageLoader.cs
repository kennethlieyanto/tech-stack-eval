using System.Collections.Concurrent;
using Avalonia.Media.Imaging;

namespace Demo.Avalonia.Services;

public sealed class ImageLoader(HttpClient http)
{
    private readonly ConcurrentDictionary<string, Task<Bitmap?>> _cache = new();

    public Task<Bitmap?> LoadAsync(string? url)
    {
        if (string.IsNullOrWhiteSpace(url) || !Uri.TryCreate(url, UriKind.Absolute, out _))
        {
            return Task.FromResult<Bitmap?>(null);
        }

        return _cache.GetOrAdd(url, LoadCoreAsync);
    }

    private async Task<Bitmap?> LoadCoreAsync(string url)
    {
        try
        {
            await using var stream = await http.GetStreamAsync(url);
            using var buffer = new MemoryStream();
            await stream.CopyToAsync(buffer);
            buffer.Position = 0;
            return new Bitmap(buffer);
        }
        catch
        {
            return null;
        }
    }
}
