
USE EcommerceDW;
GO

/* One row per shipment */
CREATE TABLE fact.FactShipment
(
    ShipmentFactKey BIGINT IDENTITY(1,1) NOT NULL,
    SourceShipmentId BIGINT NOT NULL,
    ShipmentDateKey INT NOT NULL,
    DeliveryDateKey INT NULL,
    DeliveryPartnerKey BIGINT NULL,
    DeliveryDurationMinutes INT NULL,
    IsDelivered BIT NOT NULL,

    LoadedAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),

    CONSTRAINT PK_FactShipment PRIMARY KEY (ShipmentFactKey),
    CONSTRAINT UQ_FactShipment_Source UNIQUE (SourceShipmentId),
    CONSTRAINT FK_FactShipment_ShipDate
        FOREIGN KEY (ShipmentDateKey) REFERENCES dim.DimDate(DateKey),
    CONSTRAINT FK_FactShipment_DeliveryDate
        FOREIGN KEY (DeliveryDateKey) REFERENCES dim.DimDate(DateKey),
    CONSTRAINT FK_FactShipment_Partner
        FOREIGN KEY (DeliveryPartnerKey)
        REFERENCES dim.DimDeliveryPartner(DeliveryPartnerKey)
);
GO

/* One row per cart event */
CREATE TABLE fact.FactCartEvent
(
    CartEventFactKey BIGINT IDENTITY(1,1) NOT NULL,
    SourceEventId UNIQUEIDENTIFIER NOT NULL,
    EventDateKey INT NOT NULL,
    CustomerKey BIGINT NULL,
    ProductKey BIGINT NULL,
    SellerKey BIGINT NULL,
    EventType VARCHAR(30) NOT NULL,
    Quantity INT NULL,

    LoadedAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),

    CONSTRAINT PK_FactCartEvent PRIMARY KEY (CartEventFactKey),
    CONSTRAINT UQ_FactCartEvent_Source UNIQUE (SourceEventId),
    CONSTRAINT FK_FactCartEvent_Date
        FOREIGN KEY (EventDateKey) REFERENCES dim.DimDate(DateKey),
    CONSTRAINT FK_FactCartEvent_Customer
        FOREIGN KEY (CustomerKey) REFERENCES dim.DimCustomer(CustomerKey),
    CONSTRAINT FK_FactCartEvent_Product
        FOREIGN KEY (ProductKey) REFERENCES dim.DimProduct(ProductKey),
    CONSTRAINT FK_FactCartEvent_Seller
        FOREIGN KEY (SellerKey) REFERENCES dim.DimSeller(SellerKey)
);
GO
