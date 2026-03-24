using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Diagnostics;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;
using OptimaJet.Workflow.Api;
using OptimaJet.Workflow.Api.Mongo;
using OptimaJet.Workflow.Api.Mssql;
using OptimaJet.Workflow.Api.Mysql;
using OptimaJet.Workflow.Api.Options;
using OptimaJet.Workflow.Api.Oracle;
using OptimaJet.Workflow.Api.Postgres;
using OptimaJet.Workflow.Api.Sqlite;
using OptimaJet.Workflow.Core;
using OptimaJet.Workflow.Core.Model;
using OptimaJet.Workflow.Core.Runtime;
using OptimaJet.Workflow.Plugins;
using OptimaJet.Workflow.Plugins.CustomWorkflowProviders;
using Swashbuckle.AspNetCore.SwaggerGen;
using System.Net.Mime;
using System.Text;
using System.Text.Json.Serialization;
using WorkflowApi.ActionProvider;
using WorkflowApi.Data;
using WorkflowApi.Models;
using WorkflowApi.Plugins;
using WorkflowApi.Provider.Database;
using WorkflowApi.Provider.RuleProvider;
using WorkflowApi.Swagger;

namespace WorkflowApi;

/// <summary>
/// A builder for the web application with pre-configured services and middleware.
/// </summary>
public class AppBuilder
{
    private bool _servicesConfigured;

    // Static field to store IServiceProvider
    public static IServiceProvider? ServiceProvider { get; private set; }

    /// <summary>
    /// Initializes a new instance of the <see cref="AppBuilder"/> class.
    /// </summary>
    /// <param name="args">The command-line arguments.</param>
    public AppBuilder(params string[] args)
    {
        Builder = WebApplication.CreateBuilder(args);
    }

    /// <summary>
    /// Gets the web application builder.
    /// </summary>
    public WebApplicationBuilder Builder { get; }

    /// <summary>
    /// Gets the configuration of the application.
    /// </summary>
    public Configuration Configuration => Builder.Configuration.Get<Configuration>() ?? new();

    /// <summary>
    /// Configures pre-configured services of the application.
    /// </summary>
    /// <exception cref="ArgumentOutOfRangeException">The data provider is not supported.</exception>
    public void ConfigureServices()
    {
        if (_servicesConfigured) return;

        // Default values from Configuration object being added to the configuration.
        Builder.Configuration.AddObject(Configuration);
        Builder.Configure<WorkflowApiCoreOptions>();
        Builder.Configure<WorkflowApiSecurityOptions>();
        Builder.Configure<WorkflowTenantCreationOptions>();

        // Basic ASP.NET Core services configuration.
        Builder.Services.AddSingleton(Configuration);
        Builder.Services.AddControllers().AddJsonOptions(ConfigureJson);
        Builder.Services.AddAuthentication(ConfigureAuthentication).AddJwtBearer(ConfigureJwtBearer);
        Builder.Services.AddAuthorization(ConfigureAuthorization);
        Builder.Services.AddEndpointsApiExplorer();
        Builder.Services.AddHttpClient();
        Builder.Services.AddSwaggerGen(ConfigureSwagger);
        Builder.Services.AddDbContext<DataContext>(ConfigureDbContext);

        Builder.Services.AddSingleton<IDocumentRepository>(provider =>
        {
            var scopeFactory = provider.GetRequiredService<IServiceScopeFactory>();
            return new DocumentRepository(scopeFactory.CreateScope().ServiceProvider.GetRequiredService<DataContext>());
        });
        Builder.Services.AddSingleton<IEmployeeRepository>(provider =>
        {
            var scopeFactory = provider.GetRequiredService<IServiceScopeFactory>();
            return new EmployeeRepository(scopeFactory.CreateScope().ServiceProvider.GetRequiredService<DataContext>());
        });

        // Workflow Engine API Data Provider configuration.
        // If not specified explicitly, the first found implementation will be used.
        Builder.Services.AddWorkflowApiMssql();

        if (!Configuration.MultipleTenantMode)
        {
            // Workflow Engine API quick (single-tenant) setup.
            Builder.Services.AddWorkflowApiCore(ConfigureCore);
            Builder.Services.AddWorkflowApiSecurity(ConfigureSecurity);
            Builder.Services.AddWorkflowRuntime(ConfigureWorkflowEngine);
            Console.WriteLine("Workflow Engine API is running in single-tenant mode.");
        }
        else
        {
            Console.WriteLine("Workflow Engine API is running in multi-tenant mode.");
            // Workflow Engine API multi-tenant setup.
            Builder.Services.AddWorkflowApiCore(options =>
            {
                ConfigureCore(options);
                options.DefaultTenantId = null;
            });

            Builder.Services.AddWorkflowApiSecurity(ConfigureSecurity);

            foreach (var option in Configuration.TenantsConfiguration)
            {
                option.WorkflowRuntimeCreationOptions.ConfigureWorkflowRuntime = ConfigureWorkflowRuntime;
            }

            Builder.Services.AddWorkflowTenants(
               new WorkflowTenantCreationOptions
               {
                   TenantIds = ["Tenant1"],
                   PersistenceProviderId = PersistenceProviderId.Mssql,
                   ConnectionString = "Data Source=.\\SQL2022;Initial Catalog=workflowenginedb1;Integrated Security=False;User ID=sa;Password=12345;Encrypt=False;TrustServerCertificate=True",
               },
               new WorkflowTenantCreationOptions    
               {
                   TenantIds = ["Tenant2"],
                   PersistenceProviderId = PersistenceProviderId.Mssql,
                   ConnectionString = "Data Source=.\\SQL2022;Initial Catalog=workflowenginedb2;Integrated Security=False;User ID=sa;Password=12345;Encrypt=False;TrustServerCertificate=True"
               }
           );
        }

        _servicesConfigured = true;
    }

    /// <summary>
    /// Builds the web application with pre-configured middleware.
    /// </summary>
    /// <returns>The web.application.</returns>
    public WebApplication Build()
    {
        if (!_servicesConfigured) ConfigureServices();

        var app = Builder.Build();

        // Store the IServiceProvider globally
        ServiceProvider = app.Services;

        //GenerateSwaggerDocumentation.GenerateDocumentation(app);

        if (app.Environment.IsDevelopment())
        {
            app.UseExceptionHandler(HandleException);
            app.UseSwagger();
            app.UseSwaggerUI();
        }

        app.UseHttpsRedirection();
        app.UseRouting();
        app.UseAuthentication();
        app.UseAuthorization();

        // Workflow Engine Web API endpoints mapping.
        app.MapWorkflowApi();

        app.MapControllers();

        return app;
    }

    private void HandleException(IApplicationBuilder app)
    {
        // Handling and formatting exceptions as JSON.
        app.Run(async context =>
        {
            context.Response.StatusCode = StatusCodes.Status500InternalServerError;
            context.Response.ContentType = MediaTypeNames.Application.Json;

            var exceptionHandlerPathFeature = context.Features.Get<IExceptionHandlerPathFeature>();

            if (exceptionHandlerPathFeature?.Error is not null)
            {
                await context.Response.WriteAsJsonAsync(Error.Create(exceptionHandlerPathFeature.Error));
            }
        });
    }

    private void ConfigureJson(JsonOptions options)
    {
        options.JsonSerializerOptions.Converters.Add(new JsonStringEnumConverter());
    }

    private static void ConfigureAuthentication(AuthenticationOptions options)
    {
        options.DefaultScheme = JwtBearerDefaults.AuthenticationScheme;
    }

    private void ConfigureJwtBearer(JwtBearerOptions options)
    {
        options.TokenValidationParameters = new TokenValidationParameters
        {
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(Configuration.Jwt.Key)),
            ValidIssuer = Configuration.Jwt.Issuer,
            ValidAudience = Configuration.Jwt.Audience,
            ValidateIssuerSigningKey = true,
            ValidateIssuer = true,
            ValidateAudience = true,
            ValidateLifetime = true,
        };
    }

    private static void ConfigureAuthorization(AuthorizationOptions options)
    {

    }

    private static void ConfigureSwagger(SwaggerGenOptions options)
    {
        // Swagger document configuration.
        options.SwaggerDoc("v1", new OpenApiInfo
        {
            Title = "Workflow Engine API",
            Version = "1.0",
            Description = "A Workflow Engine Web API",
        });

        // It's necessary to add the security definition to the Swagger document
        // for proper Workflow Engine API specification generation.
        options.AddSecurityDefinition(JwtBearerDefaults.AuthenticationScheme, new OpenApiSecurityScheme
        {
            In = ParameterLocation.Header,
            Type = SecuritySchemeType.Http,
            Scheme = JwtBearerDefaults.AuthenticationScheme.ToLower(),
            BearerFormat = "JWT",
            Name = "Authorization",
            Description = "Please insert JWT Bearer token into field"
        });

        options.OperationFilter<SecurityOperationFilter>();
        options.OperationFilter<OperationIdOperationFilter>();
        options.OperationFilter<DesignerOperationFilter>();
    }

    private static void ConfigureCore(WorkflowApiCoreOptions options)
    {

    }

    private static void ConfigureSecurity(WorkflowApiSecurityOptions options)
    {

    }

    private static void ConfigureWorkflowEngine(WorkflowTenantCreationOptions options)
    {
        // Additional Workflow Engine single-tenant configuration can be done here.
        options.WorkflowRuntimeCreationOptions.ConfigureWorkflowRuntime = ConfigureWorkflowRuntime;
    }

    private static void ConfigureWorkflowRuntime(WorkflowRuntime runtime)
    {
        var loopPlugin = new LoopPlugin();
        var approvalPlugin = new ApprovalPlugin();
        var auditPlugin = new AuditPlugin<TEnumActions, TEnumActionsAsync, TEnumConditions, TEnumConditionsAsync>(new AuditRepository());
        var filePlugin = new FilePlugin();

        #region ApprovalPlugin Settings

        approvalPlugin.GetUserNamesByIds += GeUserNamesByIds;
        approvalPlugin.AutoApprovalHistory = true;
        approvalPlugin.NameParameterForComment = "Comment";

        #endregion ApprovalPlugin Settings

        var basicPlugin = new BasicPlugin();

        #region BasicPlugin Settings

        //not implemented
        basicPlugin.ApproversInStageAsync += ApproversInStageAsync;

        basicPlugin.UsersInRoleAsync += UsersInRoleAsync;
        basicPlugin.CheckPredefinedActorAsync += CheckPredefinedActorAsync;
        basicPlugin.GetPredefinedIdentitiesAsync += GetPredefinedIdentitiesAsync;
        basicPlugin.UpdateDocumentStateAsync += UpdateDocumentStateAsync;

        basicPlugin.WithActors(new List<string>() { "Manager", "Author" });
        #endregion

        var employeeRepository = AppBuilder.ServiceProvider?.GetRequiredService<IEmployeeRepository>();

        // Additional Workflow Engine runtime configuration can be done here
        // for both single-tenant and multi-tenant modes.
        runtime.AsSingleServer();
        runtime.EnableCodeActions();
        runtime.WithActionProvider(new DefaultActionProvider());
        runtime.WithPlugins(null, basicPlugin, loopPlugin, filePlugin, approvalPlugin, auditPlugin);
        if (employeeRepository != null)
        {
            runtime.WithRuleProvider(new RuleProvider(employeeRepository));
        }
        runtime.Start();
    }

    private void ConfigureDbContext(DbContextOptionsBuilder options)
    {
        Console.WriteLine("Configuring DbContext with SQL Server. Connection String: {0}", Configuration.ConnectionStrings["Default"]);
        options.UseSqlServer(Configuration.ConnectionStrings["Default"]);
    }

    public static List<string> GeUserNamesByIds(List<string> idS)
    {
        var employeeRepository = AppBuilder.ServiceProvider?.GetRequiredService<IEmployeeRepository>();

        if (employeeRepository == null)
        {
            return new List<string>();
        }
        List<string> names = new List<string>();
        foreach (var id in idS)
        {
            if (Guid.TryParse(id, out Guid guid))
                names.Add(employeeRepository.GetNameById(guid));
            else
                names.Add(id);
        }
        
        return names;
    }

    public static async Task<IEnumerable<string>> ApproversInStageAsync(string stageName, ProcessInstance processInstance)
    {
        return await Task.FromResult(new List<string> { });
    }

    public static async Task<IEnumerable<string>> UsersInRoleAsync(string roleName, ProcessInstance processInstance)
    {
        var employeeRepository = AppBuilder.ServiceProvider?.GetRequiredService<IEmployeeRepository>();

        if (employeeRepository == null)
        {
            return Enumerable.Empty<string>();
        }
        var a = await Task.FromResult(employeeRepository.GetInRole(roleName));
        Console.WriteLine($"Users in role '{roleName}': {string.Join(", ", a)}");
        return await Task.FromResult(Enumerable.Empty<string>());
    }

    public static async Task<bool> CheckPredefinedActorAsync(ProcessInstance processInstance, WorkflowRuntime runtime, string parameter, string identityId)
    {
        // The method is marked async but does not use await.
        // To fix CS1998, either remove async/Task if not needed, or use await Task.Run for CPU-bound work.
        // Here, we use await Task.Run to preserve the async signature.

        return await Task.Run(() =>
        {
            var doc = GetDocument(processInstance);
            if (Guid.TryParse(identityId, out Guid id))
            {
                if (parameter == "Author")
                {
                    if (doc != null && id == doc.ContributorId)
                        return true;
                    else
                        return false;
                }

                if (parameter == "Manager")
                {
                    if (doc != null && id == doc.ApprovalId)
                        return true;
                    else
                        return false;
                }
            }

            return false;
        });
    }

    public static async Task<IEnumerable<string>> GetPredefinedIdentitiesAsync(ProcessInstance processInstance, WorkflowRuntime runtime, string parameter)
    {
        
        var doc = GetDocument(processInstance);
        if (doc == null)
            return await Task.FromResult(new List<string>());

        if (parameter == "Author")
            return await Task.FromResult(new List<string>() { doc.ContributorId.ToString() });

        if (parameter == "Manager")
            return doc.ApprovalId.HasValue ? new List<string>() { doc.ApprovalId.Value.ToString() } : new List<string>();

        return await Task.FromResult(new List<string>());
    }

    public static Workflow.Api.Domain.Document? GetDocument(ProcessInstance processInstance)
    {
        var documentRepository = AppBuilder.ServiceProvider?.GetRequiredService<IDocumentRepository>();
        if (documentRepository == null)
        {
            return null;
        }
        var doc = documentRepository.Get(processInstance.ProcessId);
        return doc;
    }

    public static async Task UpdateDocumentStateAsync(ProcessInstance processInstance, string stateName, string localizedStateName)
    {
        var docRepository = AppBuilder.ServiceProvider?.GetRequiredService<IDocumentRepository>();

        if (docRepository == null)
        {
            await Task.CompletedTask;
            return;
        }
        docRepository.ChangeState(processInstance.ProcessId, stateName, localizedStateName);
    }

    public enum TEnumActions
    {
        Action1,
        Action2
    }

    public enum TEnumActionsAsync
    {
        AsyncAction1,
        AsyncAction2
    }

    public enum TEnumConditions
    {
        Condition1,
        Condition2
    }

    public enum TEnumConditionsAsync
    {
        AsyncCondition1,
        AsyncCondition2
    }
}
