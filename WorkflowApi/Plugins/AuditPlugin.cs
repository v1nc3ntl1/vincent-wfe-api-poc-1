using OptimaJet.Workflow.Core.Runtime;
using OptimaJet.Workflow.Plugins.CustomWorkflowProviders;
using Workflow.Api.Domain;

namespace WorkflowApi.Plugins
{
    // To fix CS0246 errors, you must define or reference the missing type parameters.
    // The class 'AuditPlugin' is declared with generic type parameters (TEnumActions, TEnumActionsAsync, TEnumConditions, TEnumConditionsAsync)
    // but these are not defined anywhere in the file or project context.

    // If you intend for AuditPlugin to be a generic class, you must declare the type parameters in the class definition:
    public class AuditPlugin<TEnumActions, TEnumActionsAsync, TEnumConditions, TEnumConditionsAsync>
        : WorkflowPlugin<TEnumActions, TEnumActionsAsync, TEnumConditions, TEnumConditionsAsync>
        where TEnumActions : struct
        where TEnumActionsAsync : struct
        where TEnumConditions : struct
        where TEnumConditionsAsync : struct
    {
        private readonly IAuditRepository _auditRepository;

        public AuditPlugin(IAuditRepository auditRepository)
        {
            _auditRepository = auditRepository;
        }

        public override string Name
        {
            get { return "AuditPlugin"; }
            protected set { }
        }

        public override void OnPluginAdd(WorkflowRuntime runtime, List<string> schemes)
        {
            runtime.OnProcessActivityChanged += (sender, args) =>
            {
                var auditRecord = new AuditRecord
                {
                    Id = Guid.NewGuid(),
                    ActionName = args.ExecutedTransition?.Name ?? string.Empty,
                    ProcessId = args.ProcessInstance.ProcessId.ToString(),
                    TenantId = args.ProcessInstance.TenantId,
                    UserId = args.ProcessInstance.IdentityId,
                    Timestamp = DateTime.UtcNow,
                    AdditionalInfo = $"State changed from {args.PreviousActivityName} to {args.CurrentActivityName}"
                };

                _auditRepository.Save(auditRecord, "audit.log.txt");
            };
        }
    }
}
