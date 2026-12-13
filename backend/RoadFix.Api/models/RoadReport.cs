namespace RoadFix.Api.Models;

public class RoadReport
{
    public int Id { get; set; }
    public string UserId { get; set; } = string.Empty;

    public string DamageType { get; set; } = string.Empty; // e.g., Pothole, Crack
    public double Confidence { get; set; }
    public string Severity { get; set; } = "Medium"; // Low, Medium, High
    public string Status { get; set; } = "Submitted"; // Submitted, In Review, Fixed

    public double Latitude { get; set; }
    public double Longitude { get; set; }
    public string? Address { get; set; }

    public string ImagePath { get; set; } = string.Empty;
    public string? DetectionsJson { get; set; }
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}