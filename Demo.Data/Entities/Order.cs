using System.ComponentModel.DataAnnotations.Schema;

namespace Demo.Data.Entities;

public enum OrderStatus
{
    Pending,
    Preparing,
    Ready,
    Completed,
    Cancelled
}

public class Order : IHasTimestamps
{
    public int Id { get; set; }

    public int RestaurantId { get; set; }

    public Restaurant Restaurant { get; set; } = null!;

    public string CustomerName { get; set; } = string.Empty;

    public int? TableNumber { get; set; }

    public OrderStatus Status { get; set; } = OrderStatus.Pending;

    public string? Notes { get; set; }

    public DateTime CreatedAt { get; set; }

    public DateTime UpdatedAt { get; set; }

    public ICollection<OrderItem> Items { get; set; } = [];

    [NotMapped]
    public decimal Total => Items.Sum(item => item.UnitPrice * item.Quantity);
}
