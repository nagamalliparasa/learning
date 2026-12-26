
USE EcommerceOLTP;
GO

/* =========================================================
   PRODUCT CATALOG
   ========================================================= */

CREATE TABLE market.Categories
(
    CategoryId BIGINT IDENTITY(1,1) NOT NULL,
    ParentCategoryId BIGINT NULL,
    CategoryName NVARCHAR(120) NOT NULL,
    Slug NVARCHAR(150) NOT NULL,
    IsActive BIT NOT NULL DEFAULT 1,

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

    CONSTRAINT PK_Categories PRIMARY KEY CLUSTERED (CategoryId),
    CONSTRAINT FK_Categories_Parent FOREIGN KEY (ParentCategoryId)
        REFERENCES market.Categories(CategoryId)
);
GO

CREATE UNIQUE INDEX UX_Categories_Slug_Active
ON market.Categories(Slug)
WHERE IsDeleted = 0;
GO

CREATE TABLE market.ProductStatuses
(
    ProductStatusId INT NOT NULL,
    StatusCode VARCHAR(20) NOT NULL,
    StatusDescription NVARCHAR(100) NULL,
    IsActive BIT NOT NULL DEFAULT 1,

    CONSTRAINT PK_ProductStatuses
        PRIMARY KEY CLUSTERED (ProductStatusId),

    CONSTRAINT UQ_ProductStatuses_StatusCode
        UNIQUE (StatusCode)
);
GO

INSERT INTO market.ProductStatuses
    (ProductStatusId, StatusCode, StatusDescription)
VALUES
    (1, 'DRAFT', 'Product is being created or edited'),
    (2, 'ACTIVE', 'Product is available for purchase'),
    (3, 'INACTIVE', 'Product is temporarily unavailable'),
    (4, 'REJECTED', 'Product has been rejected');
GO

CREATE TABLE market.Products
(
    ProductId BIGINT IDENTITY(1,1) NOT NULL,
    CategoryId BIGINT NOT NULL,

    ProductName NVARCHAR(250) NOT NULL,
    Brand NVARCHAR(120) NULL,
    Description NVARCHAR(MAX) NULL,

    ProductStatusId INT NOT NULL DEFAULT 1,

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

    CONSTRAINT PK_Products
        PRIMARY KEY CLUSTERED (ProductId),

    CONSTRAINT FK_Products_Categories
        FOREIGN KEY (CategoryId)
        REFERENCES market.Categories(CategoryId),

    CONSTRAINT FK_Products_ProductStatuses
        FOREIGN KEY (ProductStatusId)
        REFERENCES market.ProductStatuses(ProductStatusId)
);
GO

CREATE INDEX IX_Products_Category_Status
ON market.Products(CategoryId, ProductStatusId)
WHERE IsDeleted = 0;
GO

CREATE TABLE market.ProductImages
(
    ProductImageId BIGINT IDENTITY(1,1) NOT NULL,
    ProductId BIGINT NOT NULL,
    ImageUrl NVARCHAR(1000) NOT NULL,
    DisplayOrder INT NOT NULL DEFAULT 0,
    IsPrimary BIT NOT NULL DEFAULT 0,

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

    CONSTRAINT PK_ProductImages PRIMARY KEY CLUSTERED (ProductImageId),
    CONSTRAINT FK_ProductImages_Products FOREIGN KEY (ProductId)
        REFERENCES market.Products(ProductId)
);
GO

CREATE INDEX IX_ProductImages_Product
ON market.ProductImages(ProductId, DisplayOrder)
WHERE IsDeleted = 0;
GO

CREATE TABLE market.ListingStatuses
(
    ListingStatusId INT NOT NULL,
    StatusCode VARCHAR(20) NOT NULL,
    StatusDescription NVARCHAR(100) NULL,
    IsActive BIT NOT NULL DEFAULT 1,

    CONSTRAINT PK_ListingStatuses
        PRIMARY KEY CLUSTERED (ListingStatusId),

    CONSTRAINT UQ_ListingStatuses_StatusCode
        UNIQUE (StatusCode)
);
GO

INSERT INTO market.ListingStatuses
    (ListingStatusId, StatusCode, StatusDescription)
VALUES
    (1, 'DRAFT', 'Listing is being created or edited'),
    (2, 'ACTIVE', 'Listing is available for purchase'),
    (3, 'INACTIVE', 'Listing is temporarily unavailable'),
    (4, 'REJECTED', 'Listing has been rejected');
GO

CREATE TABLE market.SellerListings
(
    SellerListingId BIGINT IDENTITY(1,1) NOT NULL,

    SellerId BIGINT NOT NULL,
    ProductId BIGINT NOT NULL,

    SellerSKU NVARCHAR(80) NOT NULL,

    SellingPrice DECIMAL(19,4) NOT NULL,
    MRP DECIMAL(19,4) NULL,
    CurrencyCode CHAR(3) NOT NULL DEFAULT 'INR',

    ListingStatusId INT NOT NULL DEFAULT 1,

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

    CONSTRAINT PK_SellerListings
        PRIMARY KEY CLUSTERED (SellerListingId),

    CONSTRAINT FK_SellerListings_Sellers
        FOREIGN KEY (SellerId)
        REFERENCES market.Sellers(SellerId),

    CONSTRAINT FK_SellerListings_Products
        FOREIGN KEY (ProductId)
        REFERENCES market.Products(ProductId),

    CONSTRAINT FK_SellerListings_ListingStatuses
        FOREIGN KEY (ListingStatusId)
        REFERENCES market.ListingStatuses(ListingStatusId),

    CONSTRAINT CK_SellerListings_Price
        CHECK (
            SellingPrice >= 0
            AND (MRP IS NULL OR MRP >= 0)
        )
);
GO

CREATE UNIQUE INDEX UX_SellerListings_SKU_Active
ON market.SellerListings(SellerId, SellerSKU)
WHERE IsDeleted = 0;

CREATE INDEX IX_SellerListings_Product_Status
ON market.SellerListings(ProductId, ListingStatusId)
WHERE IsDeleted = 0;
GO

/* =========================================================
   INVENTORY
   ========================================================= */

CREATE TABLE inventory.Inventory
(
    InventoryId BIGINT IDENTITY(1,1) NOT NULL,
    SellerListingId BIGINT NOT NULL,
    OnHandQuantity INT NOT NULL DEFAULT 0,
    ReservedQuantity INT NOT NULL DEFAULT 0,
    AvailableQuantity AS (OnHandQuantity - ReservedQuantity) PERSISTED,
    ReorderLevel INT NOT NULL DEFAULT 0,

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

    CONSTRAINT PK_Inventory PRIMARY KEY CLUSTERED (InventoryId),
    CONSTRAINT UQ_Inventory_SellerListing UNIQUE (SellerListingId),
    CONSTRAINT FK_Inventory_SellerListings
        FOREIGN KEY (SellerListingId)
        REFERENCES market.SellerListings(SellerListingId),
    CONSTRAINT CK_Inventory_Quantities CHECK
    (
        OnHandQuantity >= 0
        AND ReservedQuantity >= 0
        AND ReservedQuantity <= OnHandQuantity
        AND ReorderLevel >= 0
    )
);
GO

CREATE TABLE inventory.MovementTypes
(
    MovementTypeId INT NOT NULL,
    TypeCode VARCHAR(25) NOT NULL,
    TypeDescription NVARCHAR(150) NULL,
    IsActive BIT NOT NULL DEFAULT 1,

    CONSTRAINT PK_MovementTypes
        PRIMARY KEY CLUSTERED (MovementTypeId),

    CONSTRAINT UQ_MovementTypes_TypeCode
        UNIQUE (TypeCode)
);
GO
INSERT INTO inventory.MovementTypes
    (MovementTypeId, TypeCode, TypeDescription)
VALUES
    (1, 'RECEIPT', 'Stock received into inventory'),
    (2, 'RESERVATION', 'Stock reserved for an order'),
    (3, 'RELEASE', 'Previously reserved stock released'),
    (4, 'SALE', 'Stock deducted after a sale'),
    (5, 'RETURN', 'Stock returned by a customer'),
    (6, 'ADJUSTMENT', 'Manual inventory quantity adjustment');
GO
CREATE TABLE inventory.InventoryMovements
(
    InventoryMovementId BIGINT IDENTITY(1,1) NOT NULL,

    InventoryId BIGINT NOT NULL,
    MovementTypeId INT NOT NULL,

    QuantityChange INT NOT NULL,

    ReferenceType VARCHAR(30) NULL,
    ReferenceId BIGINT NULL,

    Reason NVARCHAR(300) NULL,
    CreatedBy BIGINT NULL,

    CreatedAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),

    CONSTRAINT PK_InventoryMovements
        PRIMARY KEY CLUSTERED (InventoryMovementId),

    CONSTRAINT FK_InventoryMovements_Inventory
        FOREIGN KEY (InventoryId)
        REFERENCES inventory.Inventory(InventoryId),

    CONSTRAINT FK_InventoryMovements_MovementTypes
        FOREIGN KEY (MovementTypeId)
        REFERENCES inventory.MovementTypes(MovementTypeId),

    CONSTRAINT FK_InventoryMovements_Users
        FOREIGN KEY (CreatedBy)
        REFERENCES security.Users(UserId),

    CONSTRAINT CK_InventoryMovements_Quantity
        CHECK (QuantityChange <> 0)
);
GO

CREATE INDEX IX_InventoryMovements_Inventory_Date
ON inventory.InventoryMovements(InventoryId, CreatedAt DESC);
GO

/* =========================================================
   INVENTORY RESERVATIONS
   ========================================================= */

CREATE TABLE inventory.ReservationStatuses
(
    ReservationStatusId INT NOT NULL,
    StatusCode VARCHAR(20) NOT NULL,
    StatusDescription NVARCHAR(150) NULL,
    IsActive BIT NOT NULL DEFAULT 1,

    CONSTRAINT PK_ReservationStatuses
        PRIMARY KEY CLUSTERED (ReservationStatusId),

    CONSTRAINT UQ_ReservationStatuses_StatusCode
        UNIQUE (StatusCode)
);
GO

INSERT INTO inventory.ReservationStatuses
    (ReservationStatusId, StatusCode, StatusDescription)
VALUES
    (1, 'ACTIVE', 'Inventory is currently reserved'),
    (2, 'CONSUMED', 'Reserved inventory has been used for an order'),
    (3, 'RELEASED', 'Reserved inventory has been released'),
    (4, 'EXPIRED', 'Reservation expired without being consumed');
GO

CREATE TABLE inventory.InventoryReservations
(
    InventoryReservationId BIGINT IDENTITY(1,1) NOT NULL,

    InventoryId BIGINT NOT NULL,
    OrderItemId BIGINT NOT NULL,

    ReservedQuantity INT NOT NULL,

    ReservationStatusId INT NOT NULL DEFAULT 1,

    ExpiresAt DATETIME2(3) NULL,
    ReleasedAt DATETIME2(3) NULL,

    CreatedAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),

    CONSTRAINT PK_InventoryReservations
        PRIMARY KEY CLUSTERED (InventoryReservationId),

    CONSTRAINT FK_InventoryReservations_Inventory
        FOREIGN KEY (InventoryId)
        REFERENCES inventory.Inventory(InventoryId),

    CONSTRAINT FK_InventoryReservations_ReservationStatuses
        FOREIGN KEY (ReservationStatusId)
        REFERENCES inventory.ReservationStatuses(ReservationStatusId),

    CONSTRAINT CK_InventoryReservations_Quantity
        CHECK (ReservedQuantity > 0)
);
GO

CREATE INDEX IX_InventoryReservations_Inventory_Status
ON inventory.InventoryReservations(InventoryId, ReservationStatusId);
GO
