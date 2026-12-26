
USE EcommerceDW;
GO

/* =========================================================
   FACT ORDER ITEM
   Grain: one row per source order item
   ========================================================= */

CREATE TABLE fact.FactOrderItem
(
    OrderItemFactKey BIGINT IDENTITY(1,1) NOT NULL,

    SourceOrderItemId BIGINT NOT NULL,
    OrderId BIGINT NOT NULL,

    OrderDateKey INT NOT NULL,
    CustomerKey BIGINT NOT NULL,
    SellerKey BIGINT NOT NULL,
    ProductKey BIGINT NOT NULL,
    GeographyKey BIGINT NULL,

    Quantity INT NOT NULL,
    GrossAmount DECIMAL(19,4) NOT NULL,
    DiscountAmount DECIMAL(19,4) NOT NULL,
    TaxAmount DECIMAL(19,4) NOT NULL,
    NetAmount DECIMAL(19,4) NOT NULL,

    LoadedAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),

    CONSTRAINT PK_FactOrderItem
        PRIMARY KEY (OrderItemFactKey),
    CONSTRAINT UQ_FactOrderItem_Source
        UNIQUE (SourceOrderItemId),
    CONSTRAINT FK_FactOrderItem_Date
        FOREIGN KEY (OrderDateKey) REFERENCES dim.DimDate(DateKey),
    CONSTRAINT FK_FactOrderItem_Customer
        FOREIGN KEY (CustomerKey) REFERENCES dim.DimCustomer(CustomerKey),
    CONSTRAINT FK_FactOrderItem_Seller
        FOREIGN KEY (SellerKey) REFERENCES dim.DimSeller(SellerKey),
    CONSTRAINT FK_FactOrderItem_Product
        FOREIGN KEY (ProductKey) REFERENCES dim.DimProduct(ProductKey),
    CONSTRAINT FK_FactOrderItem_Geography
        FOREIGN KEY (GeographyKey) REFERENCES dim.DimGeography(GeographyKey)
);
GO

CREATE INDEX IX_FactOrderItem_Date
ON fact.FactOrderItem(OrderDateKey);

CREATE INDEX IX_FactOrderItem_Customer_Date
ON fact.FactOrderItem(CustomerKey, OrderDateKey);

CREATE INDEX IX_FactOrderItem_Seller_Date
ON fact.FactOrderItem(SellerKey, OrderDateKey);

CREATE INDEX IX_FactOrderItem_Product_Date
ON fact.FactOrderItem(ProductKey, OrderDateKey);
GO

/* =========================================================
   FACT PAYMENT
   Grain: one row per payment transaction
   ========================================================= */

CREATE TABLE fact.FactPayment
(
    PaymentFactKey BIGINT IDENTITY(1,1) NOT NULL,
    SourcePaymentTransactionId BIGINT NOT NULL,
    PaymentId BIGINT NOT NULL,
    OrderId BIGINT NOT NULL,

    TransactionDateKey INT NOT NULL,
    PaymentMethodKey INT NOT NULL,

    TransactionAmount DECIMAL(19,4) NOT NULL,
    IsSuccessful BIT NOT NULL,

    LoadedAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),

    CONSTRAINT PK_FactPayment PRIMARY KEY (PaymentFactKey),
    CONSTRAINT UQ_FactPayment_Source
        UNIQUE (SourcePaymentTransactionId),
    CONSTRAINT FK_FactPayment_Date
        FOREIGN KEY (TransactionDateKey) REFERENCES dim.DimDate(DateKey),
    CONSTRAINT FK_FactPayment_Method
        FOREIGN KEY (PaymentMethodKey)
        REFERENCES dim.DimPaymentMethod(PaymentMethodKey)
);
GO

/* =========================================================
   FACT RETURN ITEM
   Grain: one row per returned order item
   ========================================================= */

CREATE TABLE fact.FactReturnItem
(
    ReturnItemFactKey BIGINT IDENTITY(1,1) NOT NULL,
    SourceReturnItemId BIGINT NOT NULL,
    ReturnId BIGINT NOT NULL,
    SourceOrderItemId BIGINT NOT NULL,

    ReturnDateKey INT NOT NULL,
    CustomerKey BIGINT NOT NULL,
    ProductKey BIGINT NOT NULL,
    SellerKey BIGINT NOT NULL,

    ReturnQuantity INT NOT NULL,
    RefundAmount DECIMAL(19,4) NOT NULL,

    LoadedAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),

    CONSTRAINT PK_FactReturnItem PRIMARY KEY (ReturnItemFactKey),
    CONSTRAINT UQ_FactReturnItem_Source UNIQUE (SourceReturnItemId),
    CONSTRAINT FK_FactReturnItem_Date
        FOREIGN KEY (ReturnDateKey) REFERENCES dim.DimDate(DateKey),
    CONSTRAINT FK_FactReturnItem_Customer
        FOREIGN KEY (CustomerKey) REFERENCES dim.DimCustomer(CustomerKey),
    CONSTRAINT FK_FactReturnItem_Product
        FOREIGN KEY (ProductKey) REFERENCES dim.DimProduct(ProductKey),
    CONSTRAINT FK_FactReturnItem_Seller
        FOREIGN KEY (SellerKey) REFERENCES dim.DimSeller(SellerKey)
);
GO

/* =========================================================
   FACT INVENTORY MOVEMENT
   Grain: one row per inventory movement
   ========================================================= */

CREATE TABLE fact.FactInventoryMovement
(
    InventoryMovementFactKey BIGINT IDENTITY(1,1) NOT NULL,
    SourceInventoryMovementId BIGINT NOT NULL,
    InventoryDateKey INT NOT NULL,
    ProductKey BIGINT NOT NULL,
    SellerKey BIGINT NOT NULL,

    QuantityChange INT NOT NULL,
    MovementType VARCHAR(25) NOT NULL,

    LoadedAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),

    CONSTRAINT PK_FactInventoryMovement
        PRIMARY KEY (InventoryMovementFactKey),
    CONSTRAINT UQ_FactInventoryMovement_Source
        UNIQUE (SourceInventoryMovementId),
    CONSTRAINT FK_FactInventoryMovement_Date
        FOREIGN KEY (InventoryDateKey) REFERENCES dim.DimDate(DateKey),
    CONSTRAINT FK_FactInventoryMovement_Product
        FOREIGN KEY (ProductKey) REFERENCES dim.DimProduct(ProductKey),
    CONSTRAINT FK_FactInventoryMovement_Seller
        FOREIGN KEY (SellerKey) REFERENCES dim.DimSeller(SellerKey)
);
GO

/* =========================================================
   FACT INVENTORY SNAPSHOT
   Grain: one row per seller listing per snapshot date
   ========================================================= */

CREATE TABLE fact.FactInventorySnapshot
(
    InventorySnapshotKey BIGINT IDENTITY(1,1) NOT NULL,
    SnapshotDateKey INT NOT NULL,
    ProductKey BIGINT NOT NULL,
    SellerKey BIGINT NOT NULL,

    OnHandQuantity INT NOT NULL,
    ReservedQuantity INT NOT NULL,
    AvailableQuantity INT NOT NULL,

    LoadedAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),

    CONSTRAINT PK_FactInventorySnapshot
        PRIMARY KEY (InventorySnapshotKey),
    CONSTRAINT UQ_FactInventorySnapshot_Grain
        UNIQUE (SnapshotDateKey, ProductKey, SellerKey),
    CONSTRAINT FK_FactInventorySnapshot_Date
        FOREIGN KEY (SnapshotDateKey) REFERENCES dim.DimDate(DateKey),
    CONSTRAINT FK_FactInventorySnapshot_Product
        FOREIGN KEY (ProductKey) REFERENCES dim.DimProduct(ProductKey),
    CONSTRAINT FK_FactInventorySnapshot_Seller
        FOREIGN KEY (SellerKey) REFERENCES dim.DimSeller(SellerKey),
    CONSTRAINT CK_FactInventorySnapshot_Quantity CHECK
    (
        OnHandQuantity >= 0
        AND ReservedQuantity >= 0
        AND AvailableQuantity >= 0
        AND AvailableQuantity = OnHandQuantity - ReservedQuantity
    )
);
GO
