using Microsoft.OpenApi.Writers;
using Swashbuckle.AspNetCore.Swagger;
using System.IO;

namespace WorkflowApi
{
    public class GenerateSwaggerDocumentation
    {
        public static void GenerateDocumentation(WebApplication app)
        {
            var swaggerProvider = app.Services.GetRequiredService<ISwaggerProvider>();
            var swagger = swaggerProvider.GetSwagger("v1");

            var outputPath = Path.Combine(app.Environment.ContentRootPath, ".swagger");
            Directory.CreateDirectory(outputPath);

            using (var stream = new FileStream(Path.Combine(outputPath, "swagger.yaml"), FileMode.Create))
            using (var writer = new StreamWriter(stream))
            {
                var yamlWriter = new OpenApiYamlWriter(writer);
                swagger.SerializeAsV3(yamlWriter);
            }
        }
    }

}
