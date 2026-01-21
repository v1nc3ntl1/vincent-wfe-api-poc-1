using Microsoft.EntityFrameworkCore;
using OptimaJet.Workflow.Api;
using System.Text.Json;
using Workflow.Api.Domain;
using WorkflowApi.Data.Entities;
using WorkflowApi.Data.Mssql;
using Employee = WorkflowApi.Data.Mssql.Employee;
using EmployeeRole = WorkflowApi.Data.Mssql.EmployeeRole;

namespace WorkflowApi.Data;

/// <summary>
/// Data context for handling user data.
/// </summary>
public sealed class DataContext : DbContext
{
    public DataContext(DbContextOptions<DataContext> options, IWorkflowApiPermissions permissions) : base(options)
    {
        Permissions = permissions;
    }

    /// <summary>
    /// The permissions service for handling user permissions.
    /// </summary>
    public IWorkflowApiPermissions Permissions { get; }

    /// <summary>
    /// The users in the database.
    /// </summary>
    public DbSet<User> Users { get; set; } = null!;
    public DbSet<Employee> Employees { get; set; } = null!;

    public DbSet<EmployeeRole> EmployeeRoles { get; set; }

    public DbSet<WorkflowApi.Data.Mssql.Document> Documents { get; set; } = null!;

    public DbSet<Head> VHeads { get; set; } = null!;

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Employee>()
            .HasMany(e => e.Documents)
            .WithOne(e => e.Author)
            .HasForeignKey(e => e.AuthorId);

        modelBuilder.Entity<Employee>()
            .HasMany(e => e.Documents1)
            .WithOne(e => e.Manager)
            .HasForeignKey(e => e.ManagerId);

        modelBuilder.Entity<Employee>()
            .HasMany(e => e.EmployeeRoles)
            .WithOne(r => r.Employee)
            .HasForeignKey(r => r.EmployeeId);

        modelBuilder.Entity<Mssql.Role>()
                    .HasMany(e => e.EmployeeRoles)
                    .WithOne(r => r.Role)
                    .HasForeignKey(r => r.RoleId);

        modelBuilder.Entity<Mssql.StructDivision>()
            .HasMany(e => e.StructDivision1)
            .WithOne(e => e.StructDivision2)
            .HasForeignKey(e => e.ParentId)
        ;

        modelBuilder.Entity<Mssql.EmployeeRole>()
            .HasKey(x => new { x.RoleId, x.EmployeeId });

        modelBuilder.Entity<Mssql.EmployeeRole>()
         .HasOne(x => x.Role).WithMany(x => x.EmployeeRoles);
    }
}