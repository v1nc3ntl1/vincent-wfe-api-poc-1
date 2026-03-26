using Amazon.Runtime.Internal;
using Azure.Core;
using Microsoft.AspNetCore.Http.HttpResults;
using Microsoft.AspNetCore.Mvc;
using OptimaJet.Workflow.Api;
using OptimaJet.Workflow.Core.Model;
using OptimaJet.Workflow.Core.Model.Builder;
using OptimaJet.Workflow.Core.Runtime;
using System.Collections.Specialized;
using System.Globalization;
using System.Reflection;
using System.Text;
using WorkflowApi.Swagger;
using static System.Runtime.InteropServices.JavaScript.JSType;

namespace WorkflowApi.Controllers;

/// <summary>
/// Custom endpoints that extend the built-in Workflow Engine API routes.
/// </summary>
[ApiController]
[Route("custom")]
public class WfeCustomController : ControllerBase
{
    private readonly WorkflowRuntime _workflowRuntime;

    public WfeCustomController(IServiceProvider services)
    {
        _workflowRuntime = services.GetRequiredService<IWorkflowTenantRegistry>().GetHttpContextWorkflowRuntime();
    }

    #region Schema Management

    /// <summary>
    /// Uploads a workflow scheme XML file through the Workflow Engine designer API.
    /// </summary>
    /// <param name="request">Upload request containing workflow scheme code and XML file.</param>
    /// <returns>The designer API response payload.</returns>
    [HttpPost("designer/upload")]
    [Consumes("multipart/form-data")]
    [SwaggerOperationId("custom.designer.upload")]
    public async Task<IActionResult> UploadDesignerScheme([FromForm] DesignerUploadRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.SchemeCode))
        {
            return BadRequest("The schemeCode field is required.");
        }

        if (request.File is null || request.File.Length == 0)
        {
            return BadRequest("The file field is required.");
        }

        await using var fileStream = request.File.OpenReadStream();
        var form = CreateDesignerForm("uploadscheme", request.SchemeCode);
        return await ExecuteDesignerOperationAsync(form, fileStream);
    }

    [HttpPost("designer/createschema/{schemeCode}")]
    [SwaggerOperationId("custom.designer.createschema")]
    public async Task<IActionResult> CreateSchema([FromRoute] string schemeCode)
    {
        if (string.IsNullOrWhiteSpace(schemeCode))
        {
            return BadRequest("The schemeCode route segment is required.");
        }

        Console.WriteLine("Creating schema with code: {0}", schemeCode);
        IProcessDefinitionBuilder builder = ProcessDefinitionBuilder.Create(schemeCode);

        builder.CreateActivity("StartActivity")
            .Initial()
            .State("StartState")
            .EnableSetState()
            .SetX(300)
            .SetY(100)
            .Ref(out ActivityDefinition startActivity);

        builder.CreateActivity("FinalActivity")
            .Final()
            .State("FinalState")
            .EnableSetState()
            .SetX(600)
            .SetY(100)
            .Ref(out ActivityDefinition finalActivity);


        builder.CreateCommand("go")
        .Ref(out CommandDefinition goCommand);

        builder.CreateTransition("InitialTransition", startActivity, finalActivity)
        .Direct()
        .TriggeredByCommand(goCommand)
        .Ref(out TransitionDefinition initialTransition);

        string xml = builder.ProcessDefinition.Serialize();
        Console.WriteLine("xml = {0}", xml);

        var json = System.Text.Json.JsonSerializer.Serialize(builder.ProcessDefinition);
        if (json == null)
        {
            return BadRequest();
        }

        json = $"{{ \"scheme\": {json} }}";
        Console.WriteLine("json: " + json);
        return Ok(json);
    }

    [HttpPost("designer/createschema2/{schemeCode}")]
    [SwaggerOperationId("custom.designer.createschema2")]
    public async Task<IActionResult> CreateSchema2([FromRoute] string schemeCode)
    {
        if (string.IsNullOrWhiteSpace(schemeCode))
        {
            return BadRequest("The schemeCode route segment is required.");
        }

        Console.WriteLine("Creating schema with code: {0}", schemeCode);
        IProcessDefinitionBuilder builder = ProcessDefinitionBuilder.Create(schemeCode);

        builder.CreateActivity("StartActivity")
            .Initial()
            .State("StartState")
            .EnableSetState()
            .SetX(300)
            .SetY(100)
            .Ref(out ActivityDefinition startActivity);

        builder.CreateActivity("InReview")
          .Initial()
          .State("StartState")
          .EnableSetState()
          .SetX(600)
          .SetY(100)
          .Ref(out ActivityDefinition inReviewActivity);

        builder.CreateCommand("submit")
        .Ref(out CommandDefinition submitCommand);

        builder.CreateTransition("InitialTransition", startActivity, inReviewActivity)
        .Direct()
        .TriggeredByCommand(submitCommand)
        .Ref(out TransitionDefinition submitTransition);

        builder.CreateActivity("FinalActivity")
            .Final()
            .State("FinalState")
            .EnableSetState()
            .SetX(600)
            .SetY(100)
            .Ref(out ActivityDefinition finalActivity);

        builder.CreateCommand("approve")
        .Ref(out CommandDefinition approveCommand);

        builder.CreateTransition("ApproveTransition", inReviewActivity, finalActivity)
        .Direct()
        .TriggeredByCommand(approveCommand)
        .Ref(out TransitionDefinition approveTransition);

        builder.CreateCommand("reject")
        .Ref(out CommandDefinition rejectCommand);

        builder.CreateTransition("RejectTransition", inReviewActivity, startActivity)
        .Direct()
        .TriggeredByCommand(rejectCommand)
        .Ref(out TransitionDefinition rejectTransition);

        string xml = builder.ProcessDefinition.Serialize();
        Console.WriteLine("xml = {0}", xml);

        var json = System.Text.Json.JsonSerializer.Serialize(builder.ProcessDefinition);
        if (json == null)
        {
            return BadRequest();
        }

        json = $"{{ \"scheme\": {json} }}";
        Console.WriteLine("json: " + json);
        return Ok(json);
    }

    #endregion

    [HttpPost("command/startprocess/{schemeCode}")]
    [SwaggerOperationId("custom.startprocess")]
    public async Task<IActionResult> StartProcessInstance([FromRoute] string schemeCode, [FromBody] StartProcessInstanceRequest? request)
    {
        if (string.IsNullOrWhiteSpace(schemeCode))
        {
            return BadRequest("The schemeCode route segment is required.");
        }

        var processId = Guid.NewGuid();
        var parameters = new CreateInstanceParams(schemeCode, processId);

        await _workflowRuntime.CreateInstanceAsync(parameters);

        return Ok(new StartProcessInstanceResponse(processId, schemeCode, request?.IdentityId));
    }

    [HttpPost("command/getavailablecommand/")]
    [SwaggerOperationId("custom.getavailablecommand")]
    public async Task<IActionResult> GetAvailableCommands([FromBody] GetAvailableCommandsRequest2 request)
    {
        var availableCommands = (await _workflowRuntime.GetAvailableCommandsAsync(request.ProcessId, request.IdentityIds, request.CommandNameFilter))
            .Select(WorkflowCommandDto.FromRuntime)
            .ToList();

        if (availableCommands.Count == 0)
        {
            return NotFound("No command available");
        }

        return Ok(new GetAvailableCommandsResponse(availableCommands));
    }

    [HttpPost("command/executecommand/")]
    [SwaggerOperationId("custom.executecommand")]
    public async Task<IActionResult> ExecuteCommands([FromBody] ExecuteCommandRequest2 request)
    {
        var command = new WorkflowCommand
        {
            ProcessId = request.ProcessId,
            CommandName = request.WorkflowCommand.Name,
            LocalizedName = request.WorkflowCommand.LocalizedName,
            ValidForActivityName = request.WorkflowCommand.ValidForActivityName,
            ValidForStateName = request.WorkflowCommand.ValidForStateName,
            IsForSubprocess = request.WorkflowCommand.IsForSubprocess,
            Classifier = request.WorkflowCommand.Classifier ?? default
        };

        var result = await _workflowRuntime.ExecuteCommandAsync(command, request.IdentityIds?.FirstOrDefault() ?? "", request.IdentityIds?.FirstOrDefault() ?? "");

        return Ok(result.Message);
    }

    private static NameValueCollection CreateDesignerForm(string operation, string schemeCode)
    {
        var form = new NameValueCollection(StringComparer.OrdinalIgnoreCase)
        {
            ["operation"] = operation,
            ["schemecode"] = schemeCode
        };

        return form;
    }

    private async Task<IActionResult> ExecuteDesignerOperationAsync(NameValueCollection form, Stream? fileStream)
    {
        var designerApiMethod = _workflowRuntime.GetType().GetMethod(
            "DesignerAPIAsync",
            BindingFlags.Instance | BindingFlags.Public,
            binder: null,
            types: [typeof(NameValueCollection), typeof(Stream), typeof(bool)],
            modifiers: null);

        if (designerApiMethod is null)
        {
            return StatusCode(StatusCodes.Status500InternalServerError, "Workflow runtime does not expose DesignerAPIAsync.");
        }

        var invocationResult = designerApiMethod.Invoke(_workflowRuntime, [form, fileStream, true]);
        if (invocationResult is not Task task)
        {
            return StatusCode(StatusCodes.Status500InternalServerError, "Workflow runtime DesignerAPIAsync returned an invalid task.");
        }

        await task;

        var resultProperty = task.GetType().GetProperty("Result");
        var tupleValue = resultProperty?.GetValue(task);
        var payload = tupleValue?.GetType().GetField("Item1")?.GetValue(tupleValue) as string ?? string.Empty;
        var hasError = tupleValue is not null && (bool?)tupleValue.GetType().GetField("Item2")?.GetValue(tupleValue) == true;

        if (hasError)
        {
            return BadRequest(payload);
        }

        return Content(payload, "application/json", Encoding.UTF8);
    }

    public sealed class DesignerUploadRequest
    {
        [FromForm(Name = "schemeCode")]
        public string SchemeCode { get; init; } = string.Empty;

        [FromForm(Name = "file")]
        public IFormFile? File { get; init; }
    }

    public record StartProcessInstanceRequest(
      string? IdentityId = null,
      string? Culture = null);

    public record StartProcessInstanceResponse(
      Guid ProcessId,
      string SchemeCode,
      string? IdentityId);

    public record GetAvailableCommandsRequest2(
      Guid ProcessId,
      List<string> IdentityIds,
      string? CommandNameFilter = null,
      string? Culture = null,
      bool ConditionCheck = false);

    public record GetAvailableCommandsResponse(List<WorkflowCommandDto> AvailableCommands);

    public record WorkflowCommandDto(
      Guid ProcessId,
      string Name,
      string? LocalizedName = null,
      string? ValidForActivityName = null,
      string? ValidForStateName = null,
      bool IsForSubprocess = false,
      TransitionClassifier? Classifier = null,
      List<string>? Identities = null)
    {
        public static WorkflowCommandDto FromRuntime(WorkflowCommand command) =>
            new(
                command.ProcessId,
                command.CommandName,
                command.LocalizedName,
                command.ValidForActivityName,
                command.ValidForStateName,
                command.IsForSubprocess,
                command.Classifier,
                command.Identities?.ToList());
    }

    public record ExecuteCommandRequest2(Guid ProcessId,
      List<string> IdentityIds, WorkflowCommandDto WorkflowCommand);

}