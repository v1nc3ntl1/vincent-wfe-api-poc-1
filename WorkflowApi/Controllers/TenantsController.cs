using Microsoft.AspNetCore.Mvc;
using OptimaJet.Workflow.Api.Options;
using WorkflowApi.Tenants;

namespace WorkflowApi.Controllers;

[ApiController]
[Route("tenants")]
public sealed class TenantsController : ControllerBase
{
    private readonly IServiceProvider _serviceProvider;

    public TenantsController(IServiceProvider serviceProvider)
    {
        _serviceProvider = serviceProvider;
    }

    [HttpGet]
    public IActionResult Get()
    {
        var tenantManager = GetTenantManager();
        if (tenantManager is null)
        {
            return BadRequest("Dynamic tenant management is available only in multiple-tenant mode.");
        }

        var tenants = tenantManager.GetTenants()
            .Select(tenant => new TenantResponse(tenant.Ids.ToArray()))
            .ToArray();

        return Ok(tenants);
    }

    [HttpPost]
    public IActionResult AddOrUpdate([FromBody] UpsertTenantRequest request)
    {
        var tenantManager = GetTenantManager();
        if (tenantManager is null)
        {
            return BadRequest("Dynamic tenant management is available only in multiple-tenant mode.");
        }

        var tenant = tenantManager.AddOrUpdate(request.ToOptions());
        return Ok(new TenantResponse(tenant.Ids.ToArray()));
    }

    [HttpDelete("{tenantId}")]
    public IActionResult Delete(string tenantId)
    {
        var tenantManager = GetTenantManager();
        if (tenantManager is null)
        {
            return BadRequest("Dynamic tenant management is available only in multiple-tenant mode.");
        }

        return tenantManager.Remove(tenantId) ? NoContent() : NotFound();
    }

    private IDynamicWorkflowTenantManager? GetTenantManager() =>
        _serviceProvider.GetService<IDynamicWorkflowTenantManager>();

    public sealed class UpsertTenantRequest
    {
        public string[] TenantIds { get; init; } = [];
        public string PersistenceProviderId { get; init; } = string.Empty;
        public string ConnectionString { get; init; } = string.Empty;
        public string? DatabaseSchema { get; init; }
        public int? CommandTimeout { get; init; }
        public bool DisableRuntimeAutoStart { get; init; }

        public WorkflowTenantCreationOptions ToOptions()
        {
            var options = new WorkflowTenantCreationOptions
            {
                TenantIds = TenantIds,
                PersistenceProviderId = PersistenceProviderId,
                ConnectionString = ConnectionString,
                WorkflowRuntimeCreationOptions =
                {
                    DisableRuntimeAutoStart = DisableRuntimeAutoStart
                }
            };

            if (!string.IsNullOrWhiteSpace(DatabaseSchema))
            {
                options.DataProviderCreationOptions.DatabaseSchema = DatabaseSchema;
            }

            if (CommandTimeout.HasValue)
            {
                options.DataProviderCreationOptions.CommandTimeout = CommandTimeout.Value;
            }

            return options;
        }
    }

    public sealed record TenantResponse(string[] TenantIds);
}
