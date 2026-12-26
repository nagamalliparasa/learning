
USE EcommerceOLTP;
GO

/* =========================================================
   PAYMENTS
   ========================================================= */

CREATE TABLE payments.PaymentMethods
(
    PaymentMethodId INT NOT NULL,
    StatusCode VARCHAR(25) NOT NULL,
    StatusDescription NVARCHAR(150) NULL,
    IsActive BIT NOT NULL DEFAULT 1,

    CONSTRAINT PK_PaymentMethods
        PRIMARY KEY CLUSTERED (PaymentMethodId),

    CONSTRAINT UQ_PaymentMethods_StatusCode
        UNIQUE (StatusCode)
);
GO

INSERT INTO payments.PaymentMethods
    (PaymentMethodId, StatusCode, StatusDescription)
VALUES
    (1, 'UPI',        'Payment through UPI'),
    (2, 'CARD',       'Payment through debit or credit card'),
    (3, 'NETBANKING', 'Payment through internet banking'),
    (4, 'COD',        'Cash on delivery'),
    (5, 'WALLET',     'Payment through digital wallet'),
    (6, 'SIMULATED',  'Simulated payment for testing');
GO

CREATE TABLE payments.PaymentStatuses
(
    PaymentStatusId INT NOT NULL,
    StatusCode VARCHAR(25) NOT NULL,
    StatusDescription NVARCHAR(150) NULL,
    IsActive BIT NOT NULL DEFAULT 1,

    CONSTRAINT PK_PaymentStatuses
        PRIMARY KEY CLUSTERED (PaymentStatusId),

    CONSTRAINT UQ_PaymentStatuses_StatusCode
        UNIQUE (StatusCode)
);
GO

INSERT INTO payments.PaymentStatuses
    (PaymentStatusId, StatusCode, StatusDescription)
VALUES
    (1, 'INITIATED',         'Payment process has been initiated'),
    (2, 'PENDING',           'Payment is awaiting confirmation'),
    (3, 'SUCCESS',           'Payment completed successfully'),
    (4, 'FAILED',            'Payment failed'),
    (5, 'PARTIALLY_REFUNDED','Part of the payment has been refunded'),
    (6, 'REFUNDED',          'Full payment has been refunded');
GO


CREATE TABLE payments.Payments
(
    PaymentId BIGINT IDENTITY(1,1) NOT NULL,
    OrderId BIGINT NOT NULL,

    PaymentMethodId INT NOT NULL,
    PaymentStatusId INT NOT NULL DEFAULT 1,

    Amount DECIMAL(19,4) NOT NULL,
    CurrencyCode CHAR(3) NOT NULL DEFAULT 'INR',

    IdempotencyKey NVARCHAR(100) NOT NULL,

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

    CONSTRAINT PK_Payments
        PRIMARY KEY CLUSTERED (PaymentId),

    CONSTRAINT FK_Payments_Orders
        FOREIGN KEY (OrderId)
        REFERENCES sales.Orders(OrderId),

    CONSTRAINT FK_Payments_PaymentMethods
        FOREIGN KEY (PaymentMethodId)
        REFERENCES payments.PaymentMethods(PaymentMethodId),

    CONSTRAINT FK_Payments_PaymentStatuses
        FOREIGN KEY (PaymentStatusId)
        REFERENCES payments.PaymentStatuses(PaymentStatusId),

    CONSTRAINT CK_Payments_Amount
        CHECK (Amount >= 0)
);
GO

CREATE UNIQUE INDEX UX_Payments_Idempotency
ON payments.Payments(OrderId, IdempotencyKey);

CREATE INDEX IX_Payments_Order
ON payments.Payments(OrderId, CreatedAt DESC);
GO

CREATE TABLE payments.PaymentTransactionStatuses
(
    TransactionStatusId INT NOT NULL,
    StatusCode VARCHAR(20) NOT NULL,
    StatusDescription NVARCHAR(150) NULL,
    IsActive BIT NOT NULL DEFAULT 1,

    CONSTRAINT PK_PaymentTransactionStatuses
        PRIMARY KEY CLUSTERED (TransactionStatusId),

    CONSTRAINT UQ_PaymentTransactionStatuses_StatusCode
        UNIQUE (StatusCode)
);
GO

INSERT INTO payments.PaymentTransactionStatuses
    (TransactionStatusId, StatusCode, StatusDescription)
VALUES
    (1, 'PENDING', 'Gateway transaction is awaiting confirmation'),
    (2, 'SUCCESS', 'Gateway transaction completed successfully'),
    (3, 'FAILED',  'Gateway transaction failed');
GO

CREATE TABLE payments.PaymentTransactions
(
    PaymentTransactionId BIGINT IDENTITY(1,1) NOT NULL,
    PaymentId BIGINT NOT NULL,

    TransactionReference NVARCHAR(100) NOT NULL,
    TransactionStatusId INT NOT NULL,

    GatewayResponseCode NVARCHAR(50) NULL,
    GatewayMessage NVARCHAR(300) NULL,

    TransactionAmount DECIMAL(19,4) NOT NULL,

    TransactionAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),

    CONSTRAINT PK_PaymentTransactions
        PRIMARY KEY CLUSTERED (PaymentTransactionId),

    CONSTRAINT FK_PaymentTransactions_Payments
        FOREIGN KEY (PaymentId)
        REFERENCES payments.Payments(PaymentId),

    CONSTRAINT FK_PaymentTransactions_TransactionStatuses
        FOREIGN KEY (TransactionStatusId)
        REFERENCES payments.PaymentTransactionStatuses(TransactionStatusId),

    CONSTRAINT CK_PaymentTransactions_Amount
        CHECK (TransactionAmount >= 0)
);
GO

CREATE UNIQUE INDEX UX_PaymentTransactions_Reference
ON payments.PaymentTransactions(TransactionReference);
GO

CREATE TABLE payments.PaymentAllocations
(
    PaymentAllocationId BIGINT IDENTITY(1,1) NOT NULL,
    PaymentId BIGINT NOT NULL,
    OrderItemId BIGINT NOT NULL,
    AllocatedAmount DECIMAL(19,4) NOT NULL,
    CreatedAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),

    CONSTRAINT PK_PaymentAllocations
        PRIMARY KEY CLUSTERED (PaymentAllocationId),
    CONSTRAINT FK_PaymentAllocations_Payments
        FOREIGN KEY (PaymentId) REFERENCES payments.Payments(PaymentId),
    CONSTRAINT FK_PaymentAllocations_OrderItems
        FOREIGN KEY (OrderItemId) REFERENCES sales.OrderItems(OrderItemId),
    CONSTRAINT CK_PaymentAllocations_Amount
        CHECK (AllocatedAmount >= 0)
);
GO

CREATE INDEX IX_PaymentAllocations_OrderItem
ON payments.PaymentAllocations(OrderItemId);
GO

/* =========================================================
   DELIVERY
   ========================================================= */

CREATE TABLE delivery.DeliveryPartnerStatuses
(
    PartnerStatusId INT NOT NULL,
    StatusCode VARCHAR(20) NOT NULL,
    StatusDescription NVARCHAR(150) NULL,
    IsActive BIT NOT NULL DEFAULT 1,

    CONSTRAINT PK_DeliveryPartnerStatuses
        PRIMARY KEY CLUSTERED (PartnerStatusId),

    CONSTRAINT UQ_DeliveryPartnerStatuses_StatusCode
        UNIQUE (StatusCode)
);
GO

INSERT INTO delivery.DeliveryPartnerStatuses
    (PartnerStatusId, StatusCode, StatusDescription)
VALUES
    (1, 'ACTIVE',    'Delivery partner is currently active'),
    (2, 'INACTIVE',  'Delivery partner is currently inactive'),
    (3, 'SUSPENDED', 'Delivery partner is temporarily suspended');
GO


CREATE TABLE delivery.DeliveryPartners
(
    DeliveryPartnerId BIGINT IDENTITY(1,1) NOT NULL,
    PartnerName NVARCHAR(150) NOT NULL,
    ContactPhone NVARCHAR(20) NULL,

    PartnerStatusId INT NOT NULL DEFAULT 1,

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

    CONSTRAINT PK_DeliveryPartners
        PRIMARY KEY CLUSTERED (DeliveryPartnerId),

    CONSTRAINT FK_DeliveryPartners_PartnerStatuses
        FOREIGN KEY (PartnerStatusId)
        REFERENCES delivery.DeliveryPartnerStatuses(PartnerStatusId)
);
GO

CREATE TABLE delivery.ShipmentStatuses
(
    ShipmentStatusId INT NOT NULL,
    StatusCode VARCHAR(25) NOT NULL,
    StatusDescription NVARCHAR(150) NULL,
    IsActive BIT NOT NULL DEFAULT 1,

    CONSTRAINT PK_ShipmentStatuses
        PRIMARY KEY CLUSTERED (ShipmentStatusId),

    CONSTRAINT UQ_ShipmentStatuses_StatusCode
        UNIQUE (StatusCode)
);
GO

INSERT INTO delivery.ShipmentStatuses
    (ShipmentStatusId, StatusCode, StatusDescription)
VALUES
    (1, 'PENDING',         'Shipment created but not yet picked up'),
    (2, 'PICKED_UP',       'Shipment picked up by the delivery partner'),
    (3, 'IN_TRANSIT',      'Shipment is moving between locations'),
    (4, 'OUT_FOR_DELIVERY','Shipment is out for final delivery'),
    (5, 'DELIVERED',       'Shipment successfully delivered'),
    (6, 'FAILED',          'Delivery attempt failed'),
    (7, 'RETURNED',        'Shipment returned to the seller or warehouse');
GO


CREATE TABLE delivery.Shipments
(
    ShipmentId BIGINT IDENTITY(1,1) NOT NULL,

    FulfillmentId BIGINT NOT NULL,
    DeliveryPartnerId BIGINT NULL,

    TrackingNumber NVARCHAR(100) NULL,
    ShipmentStatusId INT NOT NULL DEFAULT 1,

    ShippedAt DATETIME2(3) NULL,
    EstimatedDeliveryAt DATETIME2(3) NULL,
    DeliveredAt DATETIME2(3) NULL,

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

    CONSTRAINT PK_Shipments
        PRIMARY KEY CLUSTERED (ShipmentId),

    CONSTRAINT FK_Shipments_Fulfillments
        FOREIGN KEY (FulfillmentId)
        REFERENCES sales.SellerFulfillments(FulfillmentId),

    CONSTRAINT FK_Shipments_DeliveryPartners
        FOREIGN KEY (DeliveryPartnerId)
        REFERENCES delivery.DeliveryPartners(DeliveryPartnerId),

    CONSTRAINT FK_Shipments_ShipmentStatuses
        FOREIGN KEY (ShipmentStatusId)
        REFERENCES delivery.ShipmentStatuses(ShipmentStatusId)
);
GO

/* One shipment per fulfillment in our initial version */
CREATE UNIQUE INDEX UX_Shipments_Fulfillment
ON delivery.Shipments(FulfillmentId)
WHERE IsDeleted = 0;
GO

CREATE TABLE delivery.ShipmentEvents
(
    ShipmentEventId BIGINT IDENTITY(1,1) NOT NULL,
    ShipmentId BIGINT NOT NULL,
    EventStatus VARCHAR(25) NOT NULL,
    EventDescription NVARCHAR(300) NULL,
    EventLocation NVARCHAR(200) NULL,
    EventAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),

    CONSTRAINT PK_ShipmentEvents
        PRIMARY KEY CLUSTERED (ShipmentEventId),
    CONSTRAINT FK_ShipmentEvents_Shipments
        FOREIGN KEY (ShipmentId) REFERENCES delivery.Shipments(ShipmentId)
);
GO

CREATE INDEX IX_ShipmentEvents_Shipment_Date
ON delivery.ShipmentEvents(ShipmentId, EventAt);
GO

/* =========================================================
   RETURNS
   ========================================================= */

CREATE TABLE returns.ReturnStatuses
(
    ReturnStatusId INT NOT NULL,
    StatusCode VARCHAR(25) NOT NULL,
    StatusDescription NVARCHAR(150) NULL,
    IsActive BIT NOT NULL DEFAULT 1,

    CONSTRAINT PK_ReturnStatuses
        PRIMARY KEY CLUSTERED (ReturnStatusId),

    CONSTRAINT UQ_ReturnStatuses_StatusCode
        UNIQUE (StatusCode)
);
GO

INSERT INTO returns.ReturnStatuses
    (ReturnStatusId, StatusCode, StatusDescription)
VALUES
    (1, 'REQUESTED',        'Customer has requested a return'),
    (2, 'APPROVED',         'Return request has been approved'),
    (3, 'REJECTED',         'Return request has been rejected'),
    (4, 'PICKUP_SCHEDULED', 'Pickup has been scheduled'),
    (5, 'PICKED_UP',        'Returned items have been collected'),
    (6, 'INSPECTED',        'Returned items have been inspected'),
    (7, 'REFUNDED',         'Refund has been processed'),
    (8, 'CLOSED',           'Return process has been completed');
GO

CREATE TABLE returns.Returns
(
    ReturnId BIGINT IDENTITY(1,1) NOT NULL,
    ReturnNumber NVARCHAR(30) NOT NULL,
    CustomerId BIGINT NOT NULL,

    ReturnStatusId INT NOT NULL DEFAULT 1,
    ReturnReason NVARCHAR(300) NOT NULL,

    RequestedAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),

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

    CONSTRAINT PK_Returns
        PRIMARY KEY CLUSTERED (ReturnId),

    CONSTRAINT UQ_Returns_ReturnNumber
        UNIQUE (ReturnNumber),

    CONSTRAINT FK_Returns_Customers
        FOREIGN KEY (CustomerId)
        REFERENCES crm.Customers(CustomerId),

    CONSTRAINT FK_Returns_ReturnStatuses
        FOREIGN KEY (ReturnStatusId)
        REFERENCES returns.ReturnStatuses(ReturnStatusId)
);
GO

CREATE UNIQUE INDEX UX_Returns_ReturnNumber
ON returns.Returns(ReturnNumber);
GO

CREATE TABLE returns.ReturnItems
(
    ReturnItemId BIGINT IDENTITY(1,1) NOT NULL,
    ReturnId BIGINT NOT NULL,
    OrderItemId BIGINT NOT NULL,
    ReturnQuantity INT NOT NULL,
    ItemCondition VARCHAR(30) NULL,
    InspectionResult VARCHAR(30) NULL,
    ApprovedRefundAmount DECIMAL(19,4) NOT NULL DEFAULT 0,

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

    CONSTRAINT PK_ReturnItems PRIMARY KEY CLUSTERED (ReturnItemId),
    CONSTRAINT FK_ReturnItems_Returns
        FOREIGN KEY (ReturnId) REFERENCES returns.Returns(ReturnId),
    CONSTRAINT FK_ReturnItems_OrderItems
        FOREIGN KEY (OrderItemId) REFERENCES sales.OrderItems(OrderItemId),
    CONSTRAINT CK_ReturnItems_Quantity CHECK (ReturnQuantity > 0),
    CONSTRAINT CK_ReturnItems_Refund CHECK (ApprovedRefundAmount >= 0)
);
GO

CREATE INDEX IX_ReturnItems_OrderItem
ON returns.ReturnItems(OrderItemId);
GO

CREATE TABLE returns.ReturnStatusHistory
(
    ReturnStatusHistoryId BIGINT IDENTITY(1,1) NOT NULL,
    ReturnId BIGINT NOT NULL,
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

    CONSTRAINT PK_ReturnStatusHistory
        PRIMARY KEY CLUSTERED (ReturnStatusHistoryId),
    CONSTRAINT FK_ReturnStatusHistory_Returns
        FOREIGN KEY (ReturnId) REFERENCES returns.Returns(ReturnId),
    CONSTRAINT FK_ReturnStatusHistory_Users
        FOREIGN KEY (ChangedBy) REFERENCES security.Users(UserId)
);
GO

CREATE INDEX IX_ReturnStatusHistory_Return_Date
ON returns.ReturnStatusHistory(ReturnId, ChangedAt);
GO

/* =========================================================
   REFUNDS
   ========================================================= */


CREATE TABLE payments.RefundStatuses
(
    RefundStatusId INT NOT NULL,
    StatusCode VARCHAR(20) NOT NULL,
    StatusDescription NVARCHAR(150) NULL,
    IsActive BIT NOT NULL DEFAULT 1,

    CONSTRAINT PK_RefundStatuses
        PRIMARY KEY CLUSTERED (RefundStatusId),

    CONSTRAINT UQ_RefundStatuses_StatusCode
        UNIQUE (StatusCode)
);
GO

INSERT INTO payments.RefundStatuses
    (RefundStatusId, StatusCode, StatusDescription)
VALUES
    (1, 'PENDING', 'Refund request is awaiting processing'),
    (2, 'SUCCESS', 'Refund has been processed successfully'),
    (3, 'FAILED',  'Refund processing failed');
GO

CREATE TABLE payments.Refunds
(
    RefundId BIGINT IDENTITY(1,1) NOT NULL,

    PaymentAllocationId BIGINT NOT NULL,
    ReturnItemId BIGINT NOT NULL,

    RefundReference NVARCHAR(100) NOT NULL,
    RefundAmount DECIMAL(19,4) NOT NULL,
    RefundStatusId INT NOT NULL DEFAULT 1,

    ProcessedAt DATETIME2(3) NULL,

    CreatedAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),

    CONSTRAINT PK_Refunds
        PRIMARY KEY CLUSTERED (RefundId),

    CONSTRAINT FK_Refunds_Allocations
        FOREIGN KEY (PaymentAllocationId)
        REFERENCES payments.PaymentAllocations(PaymentAllocationId),

    CONSTRAINT FK_Refunds_ReturnItems
        FOREIGN KEY (ReturnItemId)
        REFERENCES returns.ReturnItems(ReturnItemId),

    CONSTRAINT FK_Refunds_RefundStatuses
        FOREIGN KEY (RefundStatusId)
        REFERENCES payments.RefundStatuses(RefundStatusId),

    CONSTRAINT UQ_Refunds_RefundReference
        UNIQUE (RefundReference),

    CONSTRAINT CK_Refunds_Amount
        CHECK (RefundAmount > 0)
);
GO

CREATE UNIQUE INDEX UX_Refunds_Reference
ON payments.Refunds(RefundReference);
GO

/* =========================================================
   REVIEWS
   ========================================================= */

CREATE TABLE catalog.Reviews
(
    ReviewId BIGINT IDENTITY(1,1) NOT NULL,
    CustomerId BIGINT NOT NULL,
    ProductId BIGINT NOT NULL,
    OrderItemId BIGINT NOT NULL,
    Rating TINYINT NOT NULL,
    ReviewTitle NVARCHAR(200) NULL,
    ReviewText NVARCHAR(2000) NULL,
    IsVerifiedPurchase BIT NOT NULL DEFAULT 1,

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

    CONSTRAINT PK_Reviews PRIMARY KEY CLUSTERED (ReviewId),
    CONSTRAINT FK_Reviews_Customers FOREIGN KEY (CustomerId)
        REFERENCES crm.Customers(CustomerId),
    CONSTRAINT FK_Reviews_Products FOREIGN KEY (ProductId)
        REFERENCES market.Products(ProductId),
    CONSTRAINT FK_Reviews_OrderItems FOREIGN KEY (OrderItemId)
        REFERENCES sales.OrderItems(OrderItemId),
    CONSTRAINT CK_Reviews_Rating CHECK (Rating BETWEEN 1 AND 5)
);
GO

CREATE UNIQUE INDEX UX_Reviews_OrderItem_Active
ON catalog.Reviews(OrderItemId)
WHERE IsDeleted = 0;
GO

/* =========================================================
   AUDIT LOG - APPEND ONLY
   ========================================================= */

CREATE TABLE audit.AuditActionTypes
(
    ActionTypeId INT NOT NULL,
    StatusCode VARCHAR(20) NOT NULL,
    StatusDescription NVARCHAR(150) NULL,
    IsActive BIT NOT NULL DEFAULT 1,

    CONSTRAINT PK_AuditActionTypes
        PRIMARY KEY CLUSTERED (ActionTypeId),

    CONSTRAINT UQ_AuditActionTypes_StatusCode
        UNIQUE (StatusCode)
);
GO

INSERT INTO audit.AuditActionTypes
    (ActionTypeId, StatusCode, StatusDescription)
VALUES
    (1, 'INSERT',      'A new record was created'),
    (2, 'UPDATE',      'An existing record was modified'),
    (3, 'SOFT_DELETE', 'A record was marked as deleted'),
    (4, 'RESTORE',     'A soft-deleted record was restored'),
    (5, 'ACTION',      'A business or system action was performed');
GO

CREATE TABLE audit.AuditLogs
(
    AuditLogId BIGINT IDENTITY(1,1) NOT NULL,

    ActorUserId BIGINT NULL,

    EntitySchema NVARCHAR(50) NOT NULL,
    EntityName NVARCHAR(100) NOT NULL,
    EntityKey NVARCHAR(100) NOT NULL,

    ActionTypeId INT NOT NULL,

    OldValues NVARCHAR(MAX) NULL,
    NewValues NVARCHAR(MAX) NULL,

    CorrelationId UNIQUEIDENTIFIER NULL,

    OccurredAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),

    CONSTRAINT PK_AuditLogs
        PRIMARY KEY CLUSTERED (AuditLogId),

    CONSTRAINT FK_AuditLogs_Users
        FOREIGN KEY (ActorUserId)
        REFERENCES security.Users(UserId),

    CONSTRAINT FK_AuditLogs_ActionTypes
        FOREIGN KEY (ActionTypeId)
        REFERENCES audit.AuditActionTypes(ActionTypeId)
);
GO

CREATE INDEX IX_AuditLogs_Entity
ON audit.AuditLogs(EntitySchema, EntityName, EntityKey, OccurredAt);
GO

/* =========================================================
   TRANSACTIONAL OUTBOX
   ========================================================= */

CREATE TABLE integration.OutboxEvents
(
    EventId UNIQUEIDENTIFIER NOT NULL,
    AggregateType VARCHAR(50) NOT NULL,
    AggregateId BIGINT NOT NULL,
    EventType VARCHAR(100) NOT NULL,
    Payload NVARCHAR(MAX) NOT NULL,
    CreatedAt DATETIME2(3) NOT NULL DEFAULT
    (
        CONVERT(DATETIME2(3),
            SYSUTCDATETIME() AT TIME ZONE 'UTC'
            AT TIME ZONE 'India Standard Time')
    ),
    PublishedAt DATETIME2(3) NULL,
    RetryCount INT NOT NULL DEFAULT 0,

    CONSTRAINT PK_OutboxEvents PRIMARY KEY CLUSTERED (EventId),
    CONSTRAINT CK_OutboxEvents_Payload CHECK (ISJSON(Payload) = 1),
    CONSTRAINT CK_OutboxEvents_Retry CHECK (RetryCount >= 0)
);
GO

CREATE INDEX IX_OutboxEvents_Unpublished
ON integration.OutboxEvents(CreatedAt, EventId)
WHERE PublishedAt IS NULL;
GO
