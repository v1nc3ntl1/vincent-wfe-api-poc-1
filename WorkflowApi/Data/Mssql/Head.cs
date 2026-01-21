using System.ComponentModel.DataAnnotations.Schema;

namespace WorkflowApi.Data.Mssql
{
    [Table("vHeads")]
    public class Head
    {
        public Guid Id { get; set; }
        public string Name { get; set; } = string.Empty; // Ensure non-null default value
        public Guid HeadId { get; set; }
        public string HeadName { get; set; } = string.Empty; // Ensure non-null default value
    }
}
