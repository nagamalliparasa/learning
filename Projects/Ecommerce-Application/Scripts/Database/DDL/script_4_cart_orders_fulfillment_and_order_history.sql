
USE EcommerceOLTP;
GO

/* =========================================================
   CART
   ========================================================= */


CREATE TABLE sales.CartStatuses
(
    CartStatusId INT NOT NULL,
    StatusCode VARCHAR(20) NOT NULL,
    StatusDescription NVARCHAR(150) NULL,
    IsActive BIT NOT NULL DEFAULT 1,

    CONSTRAINT PK_CartStatuses
        PRIMARY KEY CLUSTERED (CartStatusId),

    CONSTRAINT UQ_CartStatuses_StatusCode
        UNIQUE (StatusCode)
);
GO

INSERT INTO sales.CartStatuses
    (CartStatusId, StatusCode, StatusDescription)
VALUES
    (1, 'ACTIVE', 'Cart is currently active'),
    (2, 'CONVERTED', 'Cart has been converted into an order'),
    (3, 'ABANDONED', 'Cart has been abandoned by the customer');
GO

CREATE TABLE sales.Carts
(
    CartId BIGINT IDENTITY(1,1) NOT NULL,
    CustomerId BIGINT NOT NULL,

    CartStatusId INT NOT NULL DEFAULT 1,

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

    CONSTRAINT PK_Carts
        PRIMARY KEY CLUSTERED (CartId),

    CONSTRAINT FK_Carts_Customers
        FOREIGN KEY (CustomerId)
        REFERENCES crm.Customers(CustomerId),

    CONSTRAINT FK_Carts_CartStatuses
        FOREIGN KEY (CartStatusId)
        REFERENCES sales.CartStatuses(CartStatusId)
);
GO

CREATE UNIQUE INDEX UX_Carts_OneActive
ON sales.Carts(CustomerId)
WHERE CartStatusId = 1 AND IsDeleted = 0;
GO

CREATE TABLE sales.CartItems
(
    CartItemId BIGINT IDENTITY(1,1) NOT NULL,
    CartId BIGINT NOT NULL,
    SellerListingId BIGINT NOT NULL,
    Quantity INT NOT NULL,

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

    CONSTRAINT PK_CartItems PRIMARY KEY CLUSTERED (CartItemId),
    CONSTRAINT FK_CartItems_Carts FOREIGN KEY (CartId)
        REFERENCES sales.Carts(CartId),
    CONSTRAINT FK_CartItems_SellerListings FOREIGN KEY (SellerListingId)
        REFERENCES market.SellerListings(SellerListingId),
    CONSTRAINT CK_CartItems_Quantity CHECK (Quantity > 0)
);
GO




CREATE INDEX IX_CartItems_Cart
ON sales.CartItems(CartId)
WHERE IsDeleted = 0;
GO

/* =========================================================
   ORDERS
   ========================================================= */

CREATE TABLE sales.Orders
(
    OrderId BIGINT IDENTITY(1,1) NOT NULL,
    OrderNumber NVARCHAR(30) NOT NULL,
    IdempotencyKey NVARCHAR(100) NOT NULL,
    CustomerId BIGINT NOT NULL,

    ShippingAddressSnapshot NVARCHAR(MAX) NOT NULL,
    BillingAddressSnapshot NVARCHAR(MAX) NULL,

    OrderStatus VARCHAR(25) NOT NULL DEFAULT 'PENDING_PAYMENT',
    CurrencyCode CHAR(3) NOT NULL DEFAULT 'INR',

    Subtotal DECIMAL(19,4) NOT NULL,
    DiscountAmount DECIMAL(19,4) NOT NULL DEFAULT 0,
    TaxAmount DECIMAL(19,4) NOT NULL DEFAULT 0,
    ShippingAmount DECIMAL(19,4) NOT NULL DEFAULT 0,
    GrandTotal DECIMAL(19,4) NOT NULL,

    PlacedAt DATETIME2(3) NULL,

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

    CONSTRAINT PK_Orders PRIMARY KEY CLUSTERED (OrderId),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerId)
        REFERENCES crm.Customers(CustomerId),
    CONSTRAINT CK_Orders_Amounts CHECK
    (
        Subtotal >= 0 AND DiscountAmount >= 0
        AND TaxAmount >= 0 AND ShippingAmount >= 0
        AND GrandTotal >= 0
    )
);
GO

CREATE UNIQUE INDEX UX_Orders_OrderNumber
ON sales.Orders(OrderNumber);

CREATE UNIQUE INDEX UX_Orders_Idempotency
ON sales.Orders(CustomerId, IdempotencyKey);

CREATE INDEX IX_Orders_Customer_CreatedAt
ON sales.Orders(CustomerId, CreatedAt DESC)
INCLUDE (OrderNumber, OrderStatus, GrandTotal)
WHERE IsDeleted = 0;

CREATE INDEX IX_Orders_Status_CreatedAt
ON sales.Orders(OrderStatus, CreatedAt DESC)
WHERE IsDeleted = 0;
GO

/* =========================================================
   SELLER FULFILLMENTS
   ========================================================= */

CREATE TABLE sales.SellerFulfillments
(
    FulfillmentId BIGINT IDENTITY(1,1) NOT NULL,
    OrderId BIGINT NOT NULL,
    SellerId BIGINT NOT NULL,
    FulfillmentStatus VARCHAR(25) NOT NULL DEFAULT 'PENDING',
    ReadyForPickupAt DATETIME2(3) NULL,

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

    CONSTRAINT PK_SellerFulfillments
        PRIMARY KEY CLUSTERED (FulfillmentId),
    CONSTRAINT FK_Fulfillments_Orders FOREIGN KEY (OrderId)
        REFERENCES sales.Orders(OrderId),
    CONSTRAINT FK_Fulfillments_Sellers FOREIGN KEY (SellerId)
        REFERENCES market.Sellers(SellerId),
    CONSTRAINT UQ_Fulfillments_Order_Seller
        UNIQUE (OrderId, SellerId),
    CONSTRAINT UQ_Fulfillments_Id_Order_Seller
        UNIQUE (FulfillmentId, OrderId, SellerId)
);
GO

/* =========================================================
   ORDER ITEMS
   ========================================================= */

CREATE TABLE sales.OrderItems
(
    OrderItemId BIGINT IDENTITY(1,1) NOT NULL,
    OrderId BIGINT NOT NULL,
    FulfillmentId BIGINT NOT NULL,
    SellerListingId BIGINT NOT NULL,
    ProductId BIGINT NOT NULL,
    SellerId BIGINT NOT NULL,

    ProductNameSnapshot NVARCHAR(250) NOT NULL,
    SellerSKUSnapshot NVARCHAR(80) NOT NULL,

    UnitPrice DECIMAL(19,4) NOT NULL,
    Quantity INT NOT NULL,
    DiscountAmount DECIMAL(19,4) NOT NULL DEFAULT 0,
    TaxRate DECIMAL(9,4) NOT NULL DEFAULT 0,
    TaxAmount DECIMAL(19,4) NOT NULL DEFAULT 0,
    LineTotal DECIMAL(19,4) NOT NULL,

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

    CONSTRAINT PK_OrderItems PRIMARY KEY CLUSTERED (OrderItemId),
    CONSTRAINT FK_OrderItems_Orders FOREIGN KEY (OrderId)
        REFERENCES sales.Orders(OrderId),
    CONSTRAINT FK_OrderItems_FulfillmentConsistency
        FOREIGN KEY (FulfillmentId, OrderId, SellerId)
        REFERENCES sales.SellerFulfillments
            (FulfillmentId, OrderId, SellerId),
    CONSTRAINT FK_OrderItems_Listing FOREIGN KEY (SellerListingId)
        REFERENCES market.SellerListings(SellerListingId),
    CONSTRAINT FK_OrderItems_Products FOREIGN KEY (ProductId)
        REFERENCES market.Products(ProductId),
    CONSTRAINT FK_OrderItems_Sellers FOREIGN KEY (SellerId)
        REFERENCES market.Sellers(SellerId),
    CONSTRAINT CK_OrderItems_Values CHECK
    (
        UnitPrice >= 0 AND Quantity > 0
        AND DiscountAmount >= 0
        AND TaxRate >= 0 AND TaxAmount >= 0
        AND LineTotal >= 0
    )
);
GO

CREATE INDEX IX_OrderItems_Order
ON sales.OrderItems(OrderId);

CREATE INDEX IX_OrderItems_Fulfillment
ON sales.OrderItems(FulfillmentId);
GO

/* Complete reservation-to-order-item relationship */
ALTER TABLE inventory.InventoryReservations
ADD CONSTRAINT FK_InventoryReservations_OrderItems
FOREIGN KEY (OrderItemId)
REFERENCES sales.OrderItems(OrderItemId);
GO

/* =========================================================
   ORDER STATUS HISTORY - APPEND ONLY
   ========================================================= */

CREATE TABLE sales.OrderStatusHistory
(
    OrderStatusHistoryId BIGINT IDENTITY(1,1) NOT NULL,
    OrderId BIGINT NOT NULL,
    OldStatus VARCHAR(25) NULL,
    NewStatus VARCHAR(25) NOT NULL,
    ChangedBy BIGINT NULL,
    ChangeReason NVARCHAR(300) NULL,
    ChangedAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),

    CONSTRAINT PK_OrderStatusHistory
        PRIMARY KEY CLUSTERED (OrderStatusHistoryId),
    CONSTRAINT FK_OrderStatusHistory_Orders
        FOREIGN KEY (OrderId) REFERENCES sales.Orders(OrderId),
    CONSTRAINT FK_OrderStatusHistory_Users
        FOREIGN KEY (ChangedBy) REFERENCES security.Users(UserId)
);
GO

CREATE INDEX IX_OrderStatusHistory_Order_Date
ON sales.OrderStatusHistory(OrderId, ChangedAt);
GO
