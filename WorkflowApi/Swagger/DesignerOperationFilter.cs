using Microsoft.OpenApi.Any;
using Microsoft.OpenApi.Models;
using Swashbuckle.AspNetCore.SwaggerGen;

namespace WorkflowApi.Swagger;

/// <summary>
/// Adds missing OpenAPI metadata for the special Workflow Designer endpoint.
/// </summary>
public class DesignerOperationFilter : IOperationFilter
{
    /// <inheritdoc />
    public void Apply(OpenApiOperation operation, OperationFilterContext context)
    {
        var path = context.ApiDescription.RelativePath?.TrimEnd('/');
        if (!string.Equals(path, "workflow-api/designer", StringComparison.OrdinalIgnoreCase))
        {
            return;
        }

        if (string.Equals(context.ApiDescription.HttpMethod, "GET", StringComparison.OrdinalIgnoreCase))
        {
            operation.Summary ??= "Execute a Workflow Designer read operation.";
            operation.Description = "The designer GET endpoint requires the `operation` query parameter. For loading a scheme, also provide `schemecode`.";
            operation.Parameters ??= [];

            AddQueryParameter(operation, "operation", "Designer operation name, for example `load`.", required: true, example: "load");
            AddQueryParameter(operation, "schemecode", "Workflow scheme code used by operations such as `load`.", required: false, example: "MyScheme");
        }

        if (string.Equals(context.ApiDescription.HttpMethod, "POST", StringComparison.OrdinalIgnoreCase))
        {
            operation.Summary ??= "Execute a Workflow Designer write operation.";
            operation.Description = "The designer POST endpoint uses form data. Include `operation` and any operation-specific fields such as `data`, `schemecode`, or `file`.";
            operation.RequestBody = new OpenApiRequestBody
            {
                Required = true,
                Content = new Dictionary<string, OpenApiMediaType>
                {
                    ["application/x-www-form-urlencoded"] = new()
                    {
                        Schema = CreateFormSchema(includeFile: false)
                    },
                    ["multipart/form-data"] = new()
                    {
                        Schema = CreateFormSchema(includeFile: true)
                    }
                }
            };
        }
    }

    private static void AddQueryParameter(OpenApiOperation operation, string name, string description, bool required, string example)
    {
        if (operation.Parameters!.Any(p => string.Equals(p.Name, name, StringComparison.OrdinalIgnoreCase) && p.In == ParameterLocation.Query))
        {
            return;
        }

        operation.Parameters.Add(new OpenApiParameter
        {
            Name = name,
            In = ParameterLocation.Query,
            Required = required,
            Description = description,
            Schema = new OpenApiSchema
            {
                Type = "string"
            },
            Example = new OpenApiString(example)
        });
    }

    private static OpenApiSchema CreateFormSchema(bool includeFile)
    {
        var schema = new OpenApiSchema
        {
            Type = "object",
            Required = new HashSet<string> { "operation" },
            Properties = new Dictionary<string, OpenApiSchema>
            {
                ["operation"] = new()
                {
                    Type = "string",
                    Description = "Designer operation name, such as `downloadscheme` or `uploadscheme`.",
                    Example = new OpenApiString(includeFile ? "uploadscheme" : "downloadscheme")
                },
                ["schemecode"] = new()
                {
                    Type = "string",
                    Description = "Workflow scheme code for operations that target a specific scheme.",
                    Example = new OpenApiString("MyScheme")
                },
                ["data"] = new()
                {
                    Type = "string",
                    Description = "Serialized process definition payload used by operations such as `downloadscheme`."
                }
            }
        };

        if (includeFile)
        {
            schema.Properties["file"] = new OpenApiSchema
            {
                Type = "string",
                Format = "binary",
                Description = "Scheme XML file used by `uploadscheme`."
            };
        }

        return schema;
    }
}