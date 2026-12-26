
/* =========================================================
   ShopSphere Analytics
   Phase 3 - Script 01
   Database and schema creation
   ========================================================= */

USE master;
GO

IF DB_ID('EcommerceOLTP') IS NULL
BEGIN
    CREATE DATABASE EcommerceOLTP;
END;
GO

IF DB_ID('EcommerceDW') IS NULL
BEGIN
    CREATE DATABASE EcommerceDW;
END;
GO

USE EcommerceOLTP;
GO

IF SCHEMA_ID('security') IS NULL EXEC('CREATE SCHEMA security');
IF SCHEMA_ID('crm') IS NULL EXEC('CREATE SCHEMA crm');
IF SCHEMA_ID('market') IS NULL EXEC('CREATE SCHEMA market');
IF SCHEMA_ID('inventory') IS NULL EXEC('CREATE SCHEMA inventory');
IF SCHEMA_ID('sales') IS NULL EXEC('CREATE SCHEMA sales');
IF SCHEMA_ID('payments') IS NULL EXEC('CREATE SCHEMA payments');
IF SCHEMA_ID('delivery') IS NULL EXEC('CREATE SCHEMA delivery');
IF SCHEMA_ID('returns') IS NULL EXEC('CREATE SCHEMA returns');
IF SCHEMA_ID('catalog') IS NULL EXEC('CREATE SCHEMA catalog');
IF SCHEMA_ID('audit') IS NULL EXEC('CREATE SCHEMA audit');
IF SCHEMA_ID('integration') IS NULL EXEC('CREATE SCHEMA integration');
GO

USE EcommerceDW;
GO

IF SCHEMA_ID('dim') IS NULL EXEC('CREATE SCHEMA dim');
IF SCHEMA_ID('fact') IS NULL EXEC('CREATE SCHEMA fact');
IF SCHEMA_ID('agg') IS NULL EXEC('CREATE SCHEMA agg');
GO
