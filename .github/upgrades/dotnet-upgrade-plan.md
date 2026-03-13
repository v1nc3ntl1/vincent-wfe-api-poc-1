# .NET10.0 Upgrade Plan

## Execution Steps

Execute steps below sequentially one by one in the order they are listed.

1. Validate that an .NET10.0 SDK required for this upgrade is installed on the machine and if not, help to get it installed.
2. Ensure that the SDK version specified in global.json files is compatible with the .NET10.0 upgrade.
3. Upgrade Workflow.Api.Domain\Workflow.Api.Domain.csproj
4. Upgrade WorkflowApi.Client\WorkflowApi.Client.csproj
5. Upgrade WorkflowApi\WorkflowApi.csproj
6. Upgrade WorkflowApi.Client.Test\WorkflowApi.Client.Test.csproj
7. Upgrade WorkflowApi.Mvc\WorkflowApi.Mvc.csproj
8. Upgrade WorkflowApi.Client.Rpc.Test\WorkflowApi.Client.Rpc.Test.csproj
9. Upgrade WorkflowApi.Client.Data.Test\WorkflowApi.Client.Data.Test.csproj

## Settings

This section contains settings and data used by execution steps.

### Excluded projects

Table below contains projects that do belong to the dependency graph for selected projects and should not be included in the upgrade.

| Project name | Description |
|:---------------|:-----------:|

### Aggregate NuGet packages modifications across all projects

NuGet packages used across all selected projects or their dependencies that need version update in projects that reference them.

| Package Name | Current Version | New Version | Description |
|:---------------------------------------|:---------------:|:-----------:|:-------------------------------------------------|
| Microsoft.AspNetCore.Authentication.JwtBearer |8.0.6 |10.0.5 | Recommended for .NET10.0 |
| Microsoft.AspNetCore.Mvc.NewtonsoftJson |8.0.6 |10.0.5 | Recommended for .NET10.0 |
| Microsoft.EntityFrameworkCore |8.0.6 |10.0.5 | Recommended for .NET10.0 |
| Microsoft.EntityFrameworkCore.InMemory |8.0.6 |10.0.5 | Recommended for .NET10.0 |
| Microsoft.EntityFrameworkCore.SqlServer |8.0.6 |10.0.5 | Recommended for .NET10.0 |
| Newtonsoft.Json |13.0.3 |13.0.4 | Recommended for .NET10.0 |
| System.ComponentModel.Annotations |5.0.0 | | Package functionality included with framework ref |
| System.Runtime |4.3.1 | | Package functionality included with framework ref |
| System.Text.Json |8.0.5 |10.0.5 | Recommended for .NET10.0 |

### Project upgrade details

#### Workflow.Api.Domain\Workflow.Api.Domain.csproj modifications

Project properties changes:
 - Target framework should be changed from `net8.0` to `net10.0`

#### WorkflowApi.Client\WorkflowApi.Client.csproj modifications

Project properties changes:
 - Target framework should be changed from `net8.0` to `net10.0`

NuGet packages changes:
 - Newtonsoft.Json should be updated from `13.0.3` to `13.0.4` (*recommended for .NET10.0*)
 - System.Text.Json should be updated from `8.0.5` to `10.0.5` (*recommended for .NET10.0*)
 - System.ComponentModel.Annotations should be removed (*included with framework reference*)

#### WorkflowApi\WorkflowApi.csproj modifications

Project properties changes:
 - Target framework should be changed from `net8.0` to `net10.0`

NuGet packages changes:
 - Microsoft.EntityFrameworkCore should be updated from `8.0.6` to `10.0.5` (*recommended for .NET10.0*)
 - Microsoft.EntityFrameworkCore.InMemory should be updated from `8.0.6` to `10.0.5` (*recommended for .NET10.0*)
 - Microsoft.EntityFrameworkCore.SqlServer should be updated from `8.0.6` to `10.0.5` (*recommended for .NET10.0*)
 - Microsoft.AspNetCore.Mvc.NewtonsoftJson should be updated from `8.0.6` to `10.0.5` (*recommended for .NET10.0*)
 - Microsoft.AspNetCore.Authentication.JwtBearer should be updated from `8.0.6` to `10.0.5` (*recommended for .NET10.0*)
 - System.Runtime should be removed (*included with framework reference*)

#### WorkflowApi.Client.Test\WorkflowApi.Client.Test.csproj modifications

Project properties changes:
 - Target framework should be changed from `net8.0` to `net10.0`

#### WorkflowApi.Mvc\WorkflowApi.Mvc.csproj modifications

Project properties changes:
 - Target framework should be changed from `net8.0` to `net10.0`

NuGet packages changes:
 - Microsoft.AspNetCore.Mvc.NewtonsoftJson should be updated from `8.0.6` to `10.0.5` (*recommended for .NET10.0*)
 - Microsoft.EntityFrameworkCore.InMemory should be updated from `8.0.6` to `10.0.5` (*recommended for .NET10.0*)

#### WorkflowApi.Client.Rpc.Test\WorkflowApi.Client.Rpc.Test.csproj modifications

Project properties changes:
 - Target framework should be changed from `net8.0` to `net10.0`

#### WorkflowApi.Client.Data.Test\WorkflowApi.Client.Data.Test.csproj modifications

Project properties changes:
 - Target framework should be changed from `net8.0` to `net10.0`
