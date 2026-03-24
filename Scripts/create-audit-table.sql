-- ============================================
-- Create AuditRecords Table
-- Run this script on each tenant database
-- ============================================

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'AuditRecords')
BEGIN
    CREATE TABLE AuditRecords (
        Id UNIQUEIDENTIFIER NOT NULL PRIMARY KEY DEFAULT NEWID(),
        ActionName NVARCHAR(256) NOT NULL,
        ProcessId NVARCHAR(256) NOT NULL,
        UserId NVARCHAR(256) NULL,  -- Allow NULL since IdentityId can be null
        Timestamp DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        AdditionalInfo NVARCHAR(MAX) NULL,
        TenantId NVARCHAR(128) NULL
    );

    -- Create indexes for common query patterns
    CREATE NONCLUSTERED INDEX IX_AuditRecords_ProcessId 
        ON AuditRecords (ProcessId);

    CREATE NONCLUSTERED INDEX IX_AuditRecords_UserId 
        ON AuditRecords (UserId)
        WHERE UserId IS NOT NULL;

    CREATE NONCLUSTERED INDEX IX_AuditRecords_Timestamp 
        ON AuditRecords (Timestamp DESC);

    CREATE NONCLUSTERED INDEX IX_AuditRecords_TenantId 
        ON AuditRecords (TenantId)
        WHERE TenantId IS NOT NULL;

    CREATE NONCLUSTERED INDEX IX_AuditRecords_ActionName 
        ON AuditRecords (ActionName);

    PRINT 'AuditRecords table created successfully.';
END
ELSE
BEGIN
    PRINT 'AuditRecords table already exists.';
END
GO
