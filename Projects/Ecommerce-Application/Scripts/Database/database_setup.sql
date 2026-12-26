
USE master;
GO

CREATE LOGIN ecommerce_django_dev
WITH
    PASSWORD = '',
    CHECK_POLICY = ON,
    CHECK_EXPIRATION = OFF;
GO

USE EcommerceOLTP;
GO

CREATE USER django_dev
FOR LOGIN ecommerce_django_dev;
GO

ALTER ROLE db_owner
ADD MEMBER django_dev;
GO

-- Check databases:
SELECT name, state_desc
FROM sys.databases
WHERE name IN ('EcommerceOLTP', 'EcommerceDW');
GO

--check logins
SELECT name, is_disabled
FROM sys.server_principals
WHERE name = 'ecommerce_django_dev';

GO 

USE EcommerceOLTP;
GO

SELECT
    dp.name AS DatabaseUser,
    rp.name AS DatabaseRole
FROM sys.database_role_members drm
JOIN sys.database_principals dp
    ON drm.member_principal_id = dp.principal_id
JOIN sys.database_principals rp
    ON drm.role_principal_id = rp.principal_id
WHERE dp.name = 'django_dev';

SELECT *
FROM sys.server_principals
WHERE name = 'ecommerce_django_dev';


SELECT
    @@SERVERNAME AS ServerName,
    SERVERPROPERTY('MachineName') AS MachineName,
    SERVERPROPERTY('InstanceName') AS InstanceName,
    SERVERPROPERTY('Edition') AS Edition;

--verify sql server logins
SELECT
    name AS LoginName,
    type_desc AS LoginType,
    is_disabled,
    create_date
FROM sys.server_principals
WHERE type IN ('S', 'U', 'G')
ORDER BY name;
GO

--verify database users 

USE EcommerceOLTP;
GO

SELECT
    name AS UserName,
    type_desc AS UserType,
    authentication_type_desc AS AuthenticationType,
    create_date
FROM sys.database_principals
WHERE type IN ('S', 'U', 'G', 'E', 'X')
ORDER BY name;
