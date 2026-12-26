
USE EcommerceOLTP;
GO

/* =========================================================
   SECURITY
   ========================================================= */

CREATE TABLE dbo.AccountStatuses
(
    AccountStatusId INT NOT NULL,
    StatusCode VARCHAR(20) NOT NULL,
    StatusDescription NVARCHAR(100) NULL,
    IsActive BIT NOT NULL DEFAULT 1,

    CONSTRAINT PK_AccountStatuses
        PRIMARY KEY CLUSTERED (AccountStatusId),

    CONSTRAINT UQ_AccountStatuses_StatusCode
        UNIQUE (StatusCode)
);
GO

/* INSERT INTO dbo.AccountStatuses
    (AccountStatusId, StatusCode, StatusDescription)
VALUES
    (1, 'ACTIVE', 'Account is active'),
    (2, 'LOCKED', 'Account is temporarily locked'),
    (3, 'PENDING', 'Account verification is pending'),
    (4, 'SUSPENDED', 'Account is suspended');
GO */

CREATE TABLE security.Users
(
    UserId BIGINT IDENTITY(1,1) NOT NULL,
    Email NVARCHAR(255) NOT NULL,
    PasswordHash NVARCHAR(255) NOT NULL,
    Phone NVARCHAR(20) NULL,
    IsEmailVerified BIT NOT NULL DEFAULT 0,

    AccountStatusId INT NOT NULL DEFAULT 1,

    IsDeleted BIT NOT NULL DEFAULT 0,

    CreatedAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),

    UpdatedAt DATETIME2(3) NULL,
    DeletedAt DATETIME2(3) NULL,
    DeletedBy BIGINT NULL,

    CONSTRAINT PK_Users
        PRIMARY KEY CLUSTERED (UserId),

    CONSTRAINT FK_Users_AccountStatuses
        FOREIGN KEY (AccountStatusId)
        REFERENCES dbo.AccountStatuses(AccountStatusId)
);
GO

CREATE UNIQUE INDEX UX_Users_Email_Active
ON security.Users(Email)
WHERE IsDeleted = 0;
GO

CREATE TABLE security.Roles
(
    RoleId INT IDENTITY(1,1) NOT NULL,
    RoleName NVARCHAR(50) NOT NULL,
    Description NVARCHAR(255) NULL,

    IsDeleted BIT NOT NULL DEFAULT 0,
    CreatedAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),
    UpdatedAt DATETIME2(3) NULL,
    DeletedAt DATETIME2(3) NULL,
    DeletedBy BIGINT NULL,

    CONSTRAINT PK_Roles PRIMARY KEY CLUSTERED (RoleId)
);
GO

CREATE UNIQUE INDEX UX_Roles_Name_Active
ON security.Roles(RoleName)
WHERE IsDeleted = 0;
GO

CREATE TABLE security.UserRoles
(
    UserRoleId BIGINT IDENTITY(1,1) NOT NULL,
    UserId BIGINT NOT NULL,
    RoleId INT NOT NULL,
    AssignedAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),

    IsDeleted BIT NOT NULL DEFAULT 0,

    CONSTRAINT PK_UserRoles PRIMARY KEY CLUSTERED (UserRoleId),
    CONSTRAINT FK_UserRoles_Users FOREIGN KEY (UserId)
        REFERENCES security.Users(UserId),
    CONSTRAINT FK_UserRoles_Roles FOREIGN KEY (RoleId)
        REFERENCES security.Roles(RoleId)
);
GO

CREATE UNIQUE INDEX UX_UserRoles_Active
ON security.UserRoles(UserId, RoleId)
WHERE IsDeleted = 0;
GO

/* =========================================================
   CUSTOMER
   ========================================================= */

CREATE TABLE crm.Customers
(
    CustomerId BIGINT IDENTITY(1,1) NOT NULL,
    UserId BIGINT NOT NULL,
    FirstName NVARCHAR(100) NOT NULL,
    LastName NVARCHAR(100) NOT NULL,
    DateOfBirth DATE NULL,
    Gender VARCHAR(20) NULL,

    IsDeleted BIT NOT NULL DEFAULT 0,
    CreatedAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),
    UpdatedAt DATETIME2(3) NULL,
    DeletedAt DATETIME2(3) NULL,
    DeletedBy BIGINT NULL,

    CONSTRAINT PK_Customers PRIMARY KEY CLUSTERED (CustomerId),
    CONSTRAINT UQ_Customers_UserId UNIQUE (UserId),
    CONSTRAINT FK_Customers_Users FOREIGN KEY (UserId)
        REFERENCES security.Users(UserId)
);
GO

CREATE TABLE crm.CustomerAddresses
(
    CustomerAddressId BIGINT IDENTITY(1,1) NOT NULL,
    CustomerId BIGINT NOT NULL,
    AddressType VARCHAR(20) NOT NULL DEFAULT 'HOME',
    RecipientName NVARCHAR(150) NOT NULL,
    Phone NVARCHAR(20) NOT NULL,
    AddressLine1 NVARCHAR(200) NOT NULL,
    AddressLine2 NVARCHAR(200) NULL,
    Landmark NVARCHAR(150) NULL,
    City NVARCHAR(100) NOT NULL,
    State NVARCHAR(100) NOT NULL,
    PostalCode NVARCHAR(15) NOT NULL,
    CountryCode CHAR(2) NOT NULL DEFAULT 'IN',
    IsDefault BIT NOT NULL DEFAULT 0,

    IsDeleted BIT NOT NULL DEFAULT 0,
    CreatedAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),
    UpdatedAt DATETIME2(3) NULL,
    DeletedAt DATETIME2(3) NULL,
    DeletedBy BIGINT NULL,

    CONSTRAINT PK_CustomerAddresses
        PRIMARY KEY CLUSTERED (CustomerAddressId),
    CONSTRAINT FK_CustomerAddresses_Customers
        FOREIGN KEY (CustomerId)
        REFERENCES crm.Customers(CustomerId)
);
GO

CREATE INDEX IX_CustomerAddresses_Customer
ON crm.CustomerAddresses(CustomerId, IsDeleted);
GO

/* =========================================================
   SELLER
   ========================================================= */


CREATE TABLE market.SellerApprovalStatuses
(
    SellerApprovalStatusId INT NOT NULL,
    StatusCode VARCHAR(20) NOT NULL,
    StatusDescription NVARCHAR(100) NULL,
    IsActive BIT NOT NULL DEFAULT 1,

    CONSTRAINT PK_SellerApprovalStatuses
        PRIMARY KEY CLUSTERED (SellerApprovalStatusId),

    CONSTRAINT UQ_SellerApprovalStatuses_StatusCode
        UNIQUE (StatusCode)
);
GO

/* INSERT INTO market.SellerApprovalStatuses
    (SellerApprovalStatusId, StatusCode, StatusDescription)
VALUES
    (1, 'PENDING', 'Seller application is awaiting approval'),
    (2, 'APPROVED', 'Seller application has been approved'),
    (3, 'REJECTED', 'Seller application has been rejected'),
    (4, 'SUSPENDED', 'Seller account has been suspended');
GO */



CREATE TABLE market.Sellers
(
    SellerId BIGINT IDENTITY(1,1) NOT NULL,
    UserId BIGINT NOT NULL,

    BusinessName NVARCHAR(200) NOT NULL,
    LegalName NVARCHAR(200) NULL,

    GSTIN NVARCHAR(15) NULL,
    PAN NVARCHAR(10) NULL,

    SellerApprovalStatusId INT NOT NULL DEFAULT 1,

    ApprovedAt DATETIME2(3) NULL,
    ApprovedBy BIGINT NULL,

    IsDeleted BIT NOT NULL DEFAULT 0,

    CreatedAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),

    UpdatedAt DATETIME2(3) NULL,
    DeletedAt DATETIME2(3) NULL,
    DeletedBy BIGINT NULL,

    CONSTRAINT PK_Sellers
        PRIMARY KEY CLUSTERED (SellerId),

    CONSTRAINT UQ_Sellers_UserId
        UNIQUE (UserId),

    CONSTRAINT FK_Sellers_Users
        FOREIGN KEY (UserId)
        REFERENCES security.Users(UserId),

    CONSTRAINT FK_Sellers_ApprovedBy
        FOREIGN KEY (ApprovedBy)
        REFERENCES security.Users(UserId),

    CONSTRAINT FK_Sellers_SellerApprovalStatuses
        FOREIGN KEY (SellerApprovalStatusId)
        REFERENCES market.SellerApprovalStatuses(SellerApprovalStatusId)
);
GO

CREATE TABLE market.SellerAddresses
(
    SellerAddressId BIGINT IDENTITY(1,1) NOT NULL,
    SellerId BIGINT NOT NULL,
    AddressType VARCHAR(20) NOT NULL,
    AddressLine1 NVARCHAR(200) NOT NULL,
    AddressLine2 NVARCHAR(200) NULL,
    City NVARCHAR(100) NOT NULL,
    State NVARCHAR(100) NOT NULL,
    PostalCode NVARCHAR(15) NOT NULL,
    CountryCode CHAR(2) NOT NULL DEFAULT 'IN',
    ContactPhone NVARCHAR(20) NULL,

    IsDeleted BIT NOT NULL DEFAULT 0,
    CreatedAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),
    UpdatedAt DATETIME2(3) NULL,
    DeletedAt DATETIME2(3) NULL,
    DeletedBy BIGINT NULL,

    CONSTRAINT PK_SellerAddresses
        PRIMARY KEY CLUSTERED (SellerAddressId),
    CONSTRAINT FK_SellerAddresses_Sellers
        FOREIGN KEY (SellerId)
        REFERENCES market.Sellers(SellerId)
);
GO

CREATE INDEX IX_SellerAddresses_Seller
ON market.SellerAddresses(SellerId, IsDeleted);
GO
