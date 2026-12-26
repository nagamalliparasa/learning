USE EcommerceOLTP;
GO

/* Verifying schemas */
SELECT
    name AS SchemaName
FROM sys.schemas
WHERE name IN
(
    'security','crm','market','inventory','sales',
    'payments','delivery','returns','catalog',
    'audit','integration'
)
ORDER BY name;
GO


-- Verify table creation
SELECT
    s.name AS SchemaName,
    t.name AS TableName
FROM sys.tables t
JOIN sys.schemas s
    ON t.schema_id = s.schema_id
ORDER BY s.name, t.name;
GO

-- verify foreign keys creation
SELECT
    OBJECT_SCHEMA_NAME(fk.parent_object_id) AS SchemaName,
    OBJECT_NAME(fk.parent_object_id) AS TableName,
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.referenced_object_id) AS ReferencedTable,
    fk.is_disabled AS IsDisabled,
    fk.is_not_trusted AS IsNotTrusted
FROM sys.foreign_keys fk
ORDER BY SchemaName, TableName;
GO

--verify constraints
DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;
GO

--verify default timestamps 
SELECT
    s.name AS SchemaName,
    t.name AS TableName,
    c.name AS ColumnName,
    dc.definition AS DefaultDefinition
FROM sys.default_constraints dc
JOIN sys.columns c
    ON dc.parent_object_id = c.object_id
    AND dc.parent_column_id = c.column_id
JOIN sys.tables t
    ON t.object_id = c.object_id
JOIN sys.schemas s
    ON s.schema_id = t.schema_id
WHERE c.name = 'CreatedAt'
ORDER BY s.name, t.name;
GO