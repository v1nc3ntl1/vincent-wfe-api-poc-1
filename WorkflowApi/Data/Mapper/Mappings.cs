using AutoMapper;
using WorkflowApi.Data.Mssql;

namespace WorkflowApi.Data.Mapper
{
    internal static class Mappings
    {
        public static IMapper Mapper => _mapper.Value;

        private static readonly Lazy<IMapper> _mapper = new(GetMapper);

        private static readonly ILoggerFactory loggerFactory = LoggerFactory.Create(builder =>
        {
            builder.AddConsole();
        });

        private static IMapper GetMapper()
        {
            var config = new MapperConfiguration(cfg =>
            {
                // Main maps
                cfg.CreateMap<Employee, Workflow.Api.Domain.Employee>();
                cfg.CreateMap<Document, Workflow.Api.Domain.Document>();

                // Nested/reference maps required by the above types
                cfg.CreateMap<StructDivision, Workflow.Api.Domain.StructDivision>();
                cfg.CreateMap<Role, Workflow.Api.Domain.Role>();
                cfg.CreateMap<EmployeeRole, Workflow.Api.Domain.EmployeeRole>();
            }, loggerFactory);

            // Fail fast if any nested map is missing
            config.AssertConfigurationIsValid();

            return config.CreateMapper();
        }
    }
}
