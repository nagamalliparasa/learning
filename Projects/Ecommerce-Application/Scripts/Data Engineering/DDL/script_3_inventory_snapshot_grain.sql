
USE EcommerceDW;
GO

ALTER TABLE fact.FactInventorySnapshot
DROP CONSTRAINT UQ_FactInventorySnapshot_Grain;
GO

ALTER TABLE fact.FactInventorySnapshot
ADD SourceSellerListingId BIGINT NOT NULL
    CONSTRAINT DF_FactInventorySnapshot_Listing DEFAULT 0;
GO

ALTER TABLE fact.FactInventorySnapshot
ADD CONSTRAINT UQ_FactInventorySnapshot_Grain
UNIQUE (SnapshotDateKey, SourceSellerListingId);
GO
