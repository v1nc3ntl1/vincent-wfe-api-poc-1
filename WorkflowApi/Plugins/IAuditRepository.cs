using Workflow.Api.Domain;

namespace WorkflowApi.Plugins
{
    public interface IAuditRepository
    {
        void Save(AuditRecord record, string logFileName);
    }
}
