
using Workflow.Api.Domain;

namespace WorkflowApi.Provider.Database
{
    public interface IDocumentRepository
    {
        Document? InsertOrUpdate(Document doc);
        List<Document> Get(out int count, int page = 1, int pageSize = 128);
        Document? Get(Guid id, bool loadChildEntities = true);
        Document? GetByNumber(int number);
        List<Document> GetByIds(List<Guid> ids);
        void Delete(Guid[] ids);
        void ChangeState(Guid id, string nextState, string nextStateName);
        bool IsApprovalRole(Guid documentId, Guid identityId);
        IEnumerable<string> GetAuthorsBoss(Guid documentId);
    }
}
