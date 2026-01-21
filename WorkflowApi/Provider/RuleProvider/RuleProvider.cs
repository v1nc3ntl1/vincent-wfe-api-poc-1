using OptimaJet.Workflow.Core.Model;
using OptimaJet.Workflow.Core.Runtime;
using WorkflowApi.Provider.Database;

namespace WorkflowApi.Provider.RuleProvider
{
    public class RuleProvider : IWorkflowRuleProvider
    {
        private class RuleFunction
        {
            public required Func<ProcessInstance, WorkflowRuntime, string, IEnumerable<string>> GetFunction { get; set; }

            public required Func<ProcessInstance, WorkflowRuntime, string, CancellationToken, Task<IEnumerable<string>>> GetFunctionAsync { get; set; }

            public required Func<ProcessInstance, WorkflowRuntime, string, string, bool> CheckFunction { get; set; }
            public required Func<ProcessInstance, WorkflowRuntime, string, string, CancellationToken, Task<bool>> CheckFunctionAsync { get; set; }
        }

        private readonly Dictionary<string, RuleFunction> _rules = new Dictionary<string, RuleFunction>();
        private readonly Dictionary<string, RuleFunction> _asyncRules = new Dictionary<string, RuleFunction>();
        private readonly IEmployeeRepository _employeeRepository;

        public RuleProvider(IEmployeeRepository employeeRepository)
        { 
            // Register the "ApprovalRoleCheck" rule
            _rules.Add("ApprovalRoleCheck", new RuleFunction
            {
                CheckFunction = ApprovalRoleCheck,
                GetFunction = (processInstance, runtime, parameter) => new List<string> { "Approval" }, // Example implementation
                // Provide default implementations for required async members
                GetFunctionAsync = async (processInstance, runtime, parameter, token) =>
                {
                    await Task.Yield();
                    return new List<string> { "Approval" };
                },
                CheckFunctionAsync = async (processInstance, runtime, identityId, parameter, token) =>
                {
                    await Task.Yield();
                    return ApprovalRoleCheck(processInstance, runtime, identityId, parameter);
                }
            });

            _employeeRepository = employeeRepository;
        }

        public IEnumerable<string> MyRuleGet(ProcessInstance processInstance, WorkflowRuntime runtime, string parameter)
        {
            return new List<string>();
        }

        public bool MyRuleCheck(ProcessInstance processInstance, WorkflowRuntime runtime, string identityId, string parameter)
        {
            return false;
        }

        // Fix for CS1998: Add an await to ensure the method is truly asynchronous.
        // Fix for IDE0060: Parameters are required by the interface, so suppress the warning with pragma.

        #pragma warning disable IDE0060 // Remove unused parameter

        public async Task<bool> MyRuleCheckAsync(ProcessInstance processInstance, WorkflowRuntime runtime, string identityId, string parameter)
        {
            // Simulate asynchronous operation to avoid CS1998
            await Task.Yield();
            return false;
        }

        #pragma warning restore IDE0060 // Remove unused parameter
        #region Implementation of IWorkflowRuleProvider

        public List<string> GetRules(string schemeCode, NamesSearchType namesSearchType)
        {
            return _rules.Keys.Union(_asyncRules.Keys).ToList();
        }

        public List<string> GetActors(string schemeCode)
        {
            return new List<string>();
        }

        public bool Check(ProcessInstance processInstance, WorkflowRuntime runtime, string identityId, string ruleName, string parameter)
        {
            if (_rules.ContainsKey(ruleName))
                return _rules[ruleName].CheckFunction(processInstance, runtime, identityId, parameter);
            throw new NotImplementedException();
        }

        public virtual async Task<bool> CheckAsync(ProcessInstance processInstance, WorkflowRuntime runtime, string identityId, string ruleName, string parameter, CancellationToken token)
        {
            //token.ThrowIfCancellationRequested(); // You can use the transferred token at your discretion
            if (_asyncRules.ContainsKey(ruleName))
                return await _asyncRules[ruleName].CheckFunctionAsync(processInstance, runtime, identityId, parameter, token).ConfigureAwait(false);
            throw new NotImplementedException();
        }

        public IEnumerable<string> GetIdentities(ProcessInstance processInstance, WorkflowRuntime runtime, string ruleName, string parameter)
        {
            if (_rules.ContainsKey(ruleName))
                return _rules[ruleName].GetFunction(processInstance, runtime, parameter);
            throw new NotImplementedException();
        }

        public virtual async Task<IEnumerable<string>> GetIdentitiesAsync(ProcessInstance processInstance, WorkflowRuntime runtime, string ruleName, string parameter, CancellationToken token)
        {
            //token.ThrowIfCancellationRequested(); // You can use the transferred token at your discretion
            if (_asyncRules.ContainsKey(ruleName))
                return await _asyncRules[ruleName].GetFunctionAsync(processInstance, runtime, parameter, token).ConfigureAwait(false);
            throw new NotImplementedException();
        }

        public bool IsCheckAsync(string ruleName, string schemeCode)
        {
            return _asyncRules.ContainsKey(ruleName);
        }

        public bool IsGetIdentitiesAsync(string ruleName, string schemeCode)
        {
            return _asyncRules.ContainsKey(ruleName);
        }

        public bool ApprovalRoleCheck(ProcessInstance processInstance, WorkflowRuntime runtime, string identityId, string parameter)
        {
            bool hasValue = Guid.TryParse(identityId, out Guid empId);

            if (!hasValue)
                return false;

            var hasRole = _employeeRepository.CheckRole(empId, parameter);

            if (hasRole) return hasRole;

            var allEmployee = _employeeRepository.GetAll();
            var employee = allEmployee.FirstOrDefault(emp => emp.Id.ToString() == identityId &&
                emp.EmployeeRoles != null
                && emp.EmployeeRoles.Any(er => er.Role.Name == "CEO"));

            return employee != null;
        }

        #endregion
    }
}
