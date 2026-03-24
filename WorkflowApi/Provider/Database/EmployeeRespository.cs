using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Linq;
using OptimaJet.Workflow.Core.Persistence;
using Workflow.Api.Domain;
using WorkflowApi.Data.Mapper;
using WorkflowApi.Data;

namespace WorkflowApi.Provider.Database
{
    public class EmployeeRepository : IEmployeeRepository
    {
        private readonly DataContext _sampleContext;

        public EmployeeRepository(DataContext sampleContext)
        {
            _sampleContext = sampleContext;
        }

        public bool CheckRole(Guid employeeId, string roleName)
        {
            return _sampleContext.EmployeeRoles.Any(r => r.EmployeeId == employeeId && r.Role != null && r.Role.Name == roleName);
        }

        public List<Employee> GetWithPaging(string? userName = null, SortDirection sortDirection = SortDirection.Asc, Paging? paging = null)
        {
            IQueryable<WorkflowApi.Data.Mssql.Employee> data;
            if (userName == null)
            {
                data = (from emp in _sampleContext.Employees select emp);
            }
            else
            {
                var userNameUpper = userName.ToUpper();
                data = (from emp in _sampleContext.Employees
                        where EF.Functions.Like(emp.Name.ToUpper(), $"%{userNameUpper}%")
                        select emp);
            }

            var sortData = sortDirection == SortDirection.Asc ? data.OrderBy(e => e.Name) : data.OrderByDescending(e => e.Name);

            if (paging == null)
            {
                return sortData.ToList().Select(e => Mappings.Mapper.Map<Employee>(e)).ToList();
            }

            return sortData.Skip(paging.PageSize * (paging.PageIndex - 1))
                .Take(paging.PageSize).ToList().Select(e => Mappings.Mapper.Map<Employee>(e)).ToList();
        }

        public List<Employee> GetAll()
        {

            return _sampleContext.Employees
                                 .Include(x => x.EmployeeRoles)
                                 .ThenInclude(x => x.Role)
                                 .ToList().Select(e => Mappings.Mapper.Map<Employee>(e))
                                 .OrderBy(c => c.Name).ToList();
        }
        public IEnumerable<string> GetInRole(string roleName)
        {
            var a = _sampleContext.EmployeeRoles;
            Console.WriteLine("Employee count: {0}", a.Count());
            return _sampleContext.EmployeeRoles
                .Where(r => r.Role != null && r.Role.Name == roleName)
                .ToList()
                .Select(r => r.EmployeeId.ToString())
                .ToList();
        }

        public string GetNameById(Guid id)
        {
            string res = "Unknown";

            var item = _sampleContext.Employees.Find(id);
            if (item != null)
                res = item.Name;

            return res;
        }
    }
}
