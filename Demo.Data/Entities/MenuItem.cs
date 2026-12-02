namespace Demo.Data.Entities;

public class MenuItem : IHasTimestamps
{
    public int Id { get; set; }

    public int RestaurantId { get; set; }

    public Restaurant Restaurant { get; set; } = null!;

    public string Name { get; set; } = string.Empty;

    public string? Description { get; set; }

    public string Category { get; set; } = "Mains";

    public decimal Price { get; set; }

    public string? ImageUrl { get; set; }

    public bool IsAvailable { get; set; } = true;

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public ICollection<OrderItem> OrderItems { get; set; } = [];
}
