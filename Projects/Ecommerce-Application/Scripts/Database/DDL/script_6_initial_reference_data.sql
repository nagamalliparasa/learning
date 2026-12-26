
USE EcommerceOLTP;
GO

INSERT INTO security.Roles(RoleName, Description)
VALUES
    ('CUSTOMER', 'Marketplace customer'),
    ('SELLER', 'Marketplace seller'),
    ('ADMIN', 'Platform administrator');
GO
