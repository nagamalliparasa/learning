
USE EcommerceDW;
GO

/* =========================================================
   DATE DIMENSION
   ========================================================= */

CREATE TABLE dim.DimDate
(
    DateKey INT NOT NULL,
    FullDate DATE NOT NULL,
    DayNumber TINYINT NOT NULL,
    DayName NVARCHAR(15) NOT NULL,
    MonthNumber TINYINT NOT NULL,
    MonthName NVARCHAR(15) NOT NULL,
    QuarterNumber TINYINT NOT NULL,
    YearNumber SMALLINT NOT NULL,
    IsWeekend BIT NOT NULL,

    CONSTRAINT PK_DimDate PRIMARY KEY (DateKey),
    CONSTRAINT UQ_DimDate_FullDate UNIQUE (FullDate)
);
GO

/* =========================================================
   CUSTOMER DIMENSION - SCD TYPE 2
   ========================================================= */

CREATE TABLE dim.DimCustomer
(
    CustomerKey BIGINT IDENTITY(1,1) NOT NULL,
    CustomerId BIGINT NOT NULL,
    CustomerName NVARCHAR(201) NOT NULL,
    City NVARCHAR(100) NULL,
    State NVARCHAR(100) NULL,

    EffectiveFrom DATETIME2(3) NOT NULL,
    EffectiveTo DATETIME2(3) NOT NULL,
    IsCurrent BIT NOT NULL,

    CONSTRAINT PK_DimCustomer PRIMARY KEY (CustomerKey),
    CONSTRAINT CK_DimCustomer_Dates
        CHECK (EffectiveTo > EffectiveFrom)
);
GO

CREATE UNIQUE INDEX UX_DimCustomer_Current
ON dim.DimCustomer(CustomerId)
WHERE IsCurrent = 1;
GO

/* =========================================================
   SELLER DIMENSION - SCD TYPE 2
   ========================================================= */

CREATE TABLE dim.DimSeller
(
    SellerKey BIGINT IDENTITY(1,1) NOT NULL,
    SellerId BIGINT NOT NULL,
    BusinessName NVARCHAR(200) NOT NULL,
    City NVARCHAR(100) NULL,
    State NVARCHAR(100) NULL,

    EffectiveFrom DATETIME2(3) NOT NULL,
    EffectiveTo DATETIME2(3) NOT NULL,
    IsCurrent BIT NOT NULL,

    CONSTRAINT PK_DimSeller PRIMARY KEY (SellerKey),
    CONSTRAINT CK_DimSeller_Dates
        CHECK (EffectiveTo > EffectiveFrom)
);
GO

CREATE UNIQUE INDEX UX_DimSeller_Current
ON dim.DimSeller(SellerId)
WHERE IsCurrent = 1;
GO

/* =========================================================
   PRODUCT DIMENSION - SCD TYPE 2
   ========================================================= */

CREATE TABLE dim.DimProduct
(
    ProductKey BIGINT IDENTITY(1,1) NOT NULL,
    ProductId BIGINT NOT NULL,
    ProductName NVARCHAR(250) NOT NULL,
    Brand NVARCHAR(120) NULL,
    CategoryName NVARCHAR(120) NULL,

    EffectiveFrom DATETIME2(3) NOT NULL,
    EffectiveTo DATETIME2(3) NOT NULL,
    IsCurrent BIT NOT NULL,

    CONSTRAINT PK_DimProduct PRIMARY KEY (ProductKey),
    CONSTRAINT CK_DimProduct_Dates
        CHECK (EffectiveTo > EffectiveFrom)
);
GO

CREATE UNIQUE INDEX UX_DimProduct_Current
ON dim.DimProduct(ProductId)
WHERE IsCurrent = 1;
GO

/* =========================================================
   PAYMENT METHOD DIMENSION
   ========================================================= */

CREATE TABLE dim.DimPaymentMethod
(
    PaymentMethodKey INT IDENTITY(1,1) NOT NULL,
    PaymentMethodCode VARCHAR(25) NOT NULL,
    PaymentMethodName NVARCHAR(100) NOT NULL,

    CONSTRAINT PK_DimPaymentMethod
        PRIMARY KEY (PaymentMethodKey),
    CONSTRAINT UQ_DimPaymentMethod_Code
        UNIQUE (PaymentMethodCode)
);
GO

/* =========================================================
   GEOGRAPHY DIMENSION
   ========================================================= */

CREATE TABLE dim.DimGeography
(
    GeographyKey BIGINT IDENTITY(1,1) NOT NULL,
    City NVARCHAR(100) NULL,
    State NVARCHAR(100) NULL,
    CountryCode CHAR(2) NOT NULL DEFAULT 'IN',
    PostalCode NVARCHAR(15) NULL,

    CONSTRAINT PK_DimGeography PRIMARY KEY (GeographyKey)
);
GO

/* =========================================================
   DELIVERY PARTNER DIMENSION
   ========================================================= */

CREATE TABLE dim.DimDeliveryPartner
(
    DeliveryPartnerKey BIGINT IDENTITY(1,1) NOT NULL,
    DeliveryPartnerId BIGINT NOT NULL,
    PartnerName NVARCHAR(150) NOT NULL,

    CONSTRAINT PK_DimDeliveryPartner
        PRIMARY KEY (DeliveryPartnerKey),
    CONSTRAINT UQ_DimDeliveryPartner_Source
        UNIQUE (DeliveryPartnerId)
);
GO
