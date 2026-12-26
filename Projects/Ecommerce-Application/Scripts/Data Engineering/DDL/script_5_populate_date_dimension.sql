
USE EcommerceDW;
GO

DECLARE @StartDate DATE = '2025-01-01';
DECLARE @EndDate DATE = '2026-12-31';

;WITH DateSeries AS
(
    SELECT @StartDate AS CalendarDate

    UNION ALL

    SELECT DATEADD(DAY, 1, CalendarDate)
    FROM DateSeries
    WHERE CalendarDate < @EndDate
)
INSERT INTO dim.DimDate
(
    DateKey,
    FullDate,
    DayNumber,
    DayName,
    MonthNumber,
    MonthName,
    QuarterNumber,
    YearNumber,
    IsWeekend
)
SELECT
    YEAR(CalendarDate) * 10000
        + MONTH(CalendarDate) * 100
        + DAY(CalendarDate),

    CalendarDate,
    DAY(CalendarDate),
    DATENAME(WEEKDAY, CalendarDate),
    MONTH(CalendarDate),
    DATENAME(MONTH, CalendarDate),
    DATEPART(QUARTER, CalendarDate),
    YEAR(CalendarDate),

    CASE
        WHEN DATEDIFF(DAY, '19000101', CalendarDate) % 7 IN (5, 6)
            THEN 1
        ELSE 0
    END
FROM DateSeries
OPTION (MAXRECURSION 0);
GO

