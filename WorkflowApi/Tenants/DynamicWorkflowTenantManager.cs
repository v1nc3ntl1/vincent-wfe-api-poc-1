using OptimaJet.Workflow.Api;
using OptimaJet.Workflow.Api.Options;
using System.Collections.Concurrent;
using System.Reflection;

namespace WorkflowApi.Tenants;

public interface IDynamicWorkflowTenantManager
{
    IReadOnlyCollection<IWorkflowTenant> GetTenants();
    IWorkflowTenant AddOrUpdate(WorkflowTenantCreationOptions options);
    void AddOrUpdate(IEnumerable<WorkflowTenantCreationOptions> options);
    bool Remove(string tenantId);
}

public sealed class DynamicWorkflowTenantManager : IDynamicWorkflowTenantManager
{
    private static readonly FieldInfo TenantRegistryTenantsField = typeof(IWorkflowTenantRegistry).Assembly
        .GetType("OptimaJet.Workflow.Api.Services.TenantRegistry")?
        .GetField("_tenants", BindingFlags.Instance | BindingFlags.NonPublic)
        ?? throw new InvalidOperationException("Unable to access the workflow tenant registry internals.");

    private readonly IWorkflowTenantFactory _tenantFactory;
    private readonly IWorkflowTenantRegistry _tenantRegistry;
    private readonly object _syncRoot = new();

    public DynamicWorkflowTenantManager(IWorkflowTenantFactory tenantFactory, IWorkflowTenantRegistry tenantRegistry)
    {
        _tenantFactory = tenantFactory;
        _tenantRegistry = tenantRegistry;
    }

    public IReadOnlyCollection<IWorkflowTenant> GetTenants() =>
        _tenantRegistry.Tenants
            .Distinct()
            .OrderBy(tenant => tenant.Ids.FirstOrDefault())
            .ToArray();

    public void AddOrUpdate(IEnumerable<WorkflowTenantCreationOptions> options)
    {
        foreach (var option in options)
        {
            AddOrUpdate(option);
        }
    }

    public IWorkflowTenant AddOrUpdate(WorkflowTenantCreationOptions options)
    {
        ArgumentNullException.ThrowIfNull(options);
        Normalize(options);

        var newTenant = _tenantFactory.Create(options);
        List<IWorkflowTenant> tenantsToStop;

        lock (_syncRoot)
        {
            var tenantMap = GetTenantMap();
            var normalizedIds = new HashSet<string>(newTenant.Ids, StringComparer.OrdinalIgnoreCase);

            tenantsToStop = tenantMap.Values
                .Distinct()
                .Where(existingTenant => existingTenant.Ids.Any(normalizedIds.Contains))
                .ToList();

            foreach (var existingTenant in tenantsToStop)
            {
                foreach (var existingTenantId in existingTenant.Ids)
                {
                    tenantMap.TryRemove(existingTenantId, out _);
                }
            }

            foreach (var newTenantId in newTenant.Ids)
            {
                tenantMap[newTenantId] = newTenant;
            }
        }

        foreach (var tenantToStop in tenantsToStop)
        {
            StopRuntime(tenantToStop);
        }

        return newTenant;
    }

    public bool Remove(string tenantId)
    {
        if (string.IsNullOrWhiteSpace(tenantId))
        {
            throw new ArgumentException("Tenant id is required.", nameof(tenantId));
        }

        IWorkflowTenant? tenantToRemove;

        lock (_syncRoot)
        {
            var tenantMap = GetTenantMap();
            if (!tenantMap.TryGetValue(tenantId, out tenantToRemove))
            {
                return false;
            }

            foreach (var id in tenantToRemove.Ids)
            {
                tenantMap.TryRemove(id, out _);
            }
        }

        StopRuntime(tenantToRemove);
        return true;
    }

    private ConcurrentDictionary<string, IWorkflowTenant> GetTenantMap() =>
        (ConcurrentDictionary<string, IWorkflowTenant>)(TenantRegistryTenantsField.GetValue(_tenantRegistry)
            ?? throw new InvalidOperationException("Workflow tenant registry is not initialized."));

    private static void Normalize(WorkflowTenantCreationOptions options)
    {
        if (options.TenantIds is null || options.TenantIds.Length == 0)
        {
            throw new ArgumentException("At least one tenant id is required.", nameof(options));
        }

        if (string.IsNullOrWhiteSpace(options.ConnectionString))
        {
            throw new ArgumentException("Connection string is required.", nameof(options));
        }

        if (string.IsNullOrWhiteSpace(options.PersistenceProviderId))
        {
            throw new ArgumentException("Persistence provider id is required.", nameof(options));
        }

        options.TenantIds = options.TenantIds
            .Where(id => !string.IsNullOrWhiteSpace(id))
            .Distinct(StringComparer.OrdinalIgnoreCase)
            .ToArray();

        options.WorkflowRuntimeCreationOptions ??= new WorkflowRuntimeCreationOptions();
        options.WorkflowRuntimeCreationOptions.ConfigureWorkflowRuntime ??= AppBuilder.ConfigureWorkflowRuntime;
    }

    private static void StopRuntime(IWorkflowTenant tenant)
    {
        tenant.WorkflowRuntime
            .GetType()
            .GetMethod("Stop", Type.EmptyTypes)
            ?.Invoke(tenant.WorkflowRuntime, null);
    }
}
