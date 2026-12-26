
USE EcommerceDW;
GO


INSERT INTO dim.DimPaymentMethod
(
    PaymentMethodCode,
    PaymentMethodName
)
VALUES
    ('UPI', 'Unified Payments Interface'),
    ('CARD', 'Credit or debit card'),
    ('NETBANKING', 'Net banking'),
    ('COD', 'Cash on delivery'),
    ('WALLET', 'Digital wallet'),
    ('SIMULATED', 'Simulated payment');
GO
