namespace Demo.Data.Entities;

public class Restaurant : IHasTimestamps
{
    public int Id { get; set; }

    public string Name { get; set; } = string.Empty;

    public string? Description { get; set; }

    public string Cuisine { get; set; } = string.Empty;

    public string Address { get; set; } = string.Empty;

    public string? Phone { get; set; }

    public string? ImageUrl { get; set; }

    public double Rating { get; set; }

    public bool IsOpen { get; set; } = true;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public ICollection<MenuItem> MenuItems { get; set; } = [];

    public ICollection<Order> Orders { get; set; } = [];
}
