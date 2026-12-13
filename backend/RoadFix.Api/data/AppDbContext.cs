using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;
using RoadFix.Api.Models;

namespace RoadFix.Api.Data;

public class AppDbContext : IdentityDbContext<IdentityUser>
{
    public AppDbContext(DbContextOptions<AppDbContext> options) : base(options)
    {
    }

    public DbSet<RoadReport> RoadReports => Set<RoadReport>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.Entity<RoadReport>(entity =>
        {
            entity.Property(r => r.UserId).HasMaxLength(450).IsRequired();
            entity.Property(r => r.DamageType).HasMaxLength(100).IsRequired();
            entity.Property(r => r.Severity).HasMaxLength(30).IsRequired();
            entity.Property(r => r.Status).HasMaxLength(30).IsRequired();
            entity.Property(r => r.ImagePath).HasMaxLength(500).IsRequired();

            entity.HasOne<IdentityUser>()
                  .WithMany()
                  .HasForeignKey(r => r.UserId)
                  .OnDelete(DeleteBehavior.Cascade);
        });
    }
}