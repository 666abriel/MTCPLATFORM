-- ================================================================
--  Contactor Counter – Complete Database Schema  v3
--  Database: DB_IIOT  |  Run once on target server
-- ================================================================
USE DB_IIOT;
GO

-- ── 1. Location Master ──────────────────────────────────────
IF OBJECT_ID('dbo.tbl_ContactorLocation','U') IS NULL
CREATE TABLE [dbo].[tbl_ContactorLocation] (
    [LocationID]  nvarchar(50) NOT NULL CONSTRAINT PK_CLocation PRIMARY KEY,
    [Plant]       nvarchar(50) NULL,
    [Floor]       nvarchar(50) NULL,
    [LineName]    nvarchar(50) NULL,
    [StationName] nvarchar(50) NULL
);
GO

-- ── 2. Contactor Type Master ────────────────────────────────
IF OBJECT_ID('dbo.tbl_ContactorType','U') IS NULL
CREATE TABLE [dbo].[tbl_ContactorType] (
    [ContactorID]    nvarchar(50)  NOT NULL CONSTRAINT PK_CType PRIMARY KEY,
    [ContactorRef]   nvarchar(50)  NULL,
    [ContactorSpec]  nvarchar(MAX) NULL,
    [ContactorAlt]   nvarchar(50)  NULL,
    [ContactorGroup] nchar(10)     NULL,
    [MaxCount]       int           NULL  -- operating life (e.g. 1,000,000 cycles)
);
GO

-- ── 3. Contactor Counter (live data) ────────────────────────
--    ContactorPSN must be globally unique.
--    Check for duplicates before enabling the unique index.
IF OBJECT_ID('dbo.tbl_ContactorCounter','U') IS NULL
CREATE TABLE [dbo].[tbl_ContactorCounter] (
    [LocationID]     nvarchar(50) NOT NULL,
    [ContactorPSN]   nvarchar(50) NOT NULL,  -- Physical Serial Number, globally unique
    [ContactorType]  nvarchar(50) NULL,
    [ContactorName]  nvarchar(50) NULL,
    [Counter]        int          NULL DEFAULT 0,
    [AddressPLC]     nvarchar(50) NULL,
    [InstallDate]    datetime     NULL,
    [LastPMDate]     datetime     NULL,
    [LastPMBy]       nvarchar(50) NULL,
    [PLCWriteValue]  nvarchar(50) NULL,
    [PLCWriteStatus] nvarchar(50) NULL,
    [PLCWriteBy]     nvarchar(50) NULL,
    [PLCWriteAt]     nvarchar(50) NULL,
    [CreatedAt]      datetime     NOT NULL DEFAULT GETDATE(),
    CONSTRAINT PK_CCounter PRIMARY KEY (LocationID, ContactorPSN),
    CONSTRAINT FK_CCounter_Loc  FOREIGN KEY (LocationID)  REFERENCES tbl_ContactorLocation(LocationID),
    CONSTRAINT FK_CCounter_Type FOREIGN KEY (ContactorType) REFERENCES tbl_ContactorType(ContactorID)
);
GO

-- Global uniqueness of PSN (run AFTER fixing any duplicates):
-- SELECT ContactorPSN, COUNT(*) n FROM tbl_ContactorCounter
-- GROUP BY ContactorPSN HAVING COUNT(*) > 1;
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='UIX_CCounter_PSN'
              AND object_id=OBJECT_ID('dbo.tbl_ContactorCounter'))
    CREATE UNIQUE NONCLUSTERED INDEX [UIX_CCounter_PSN]
        ON [dbo].[tbl_ContactorCounter] ([ContactorPSN])
        WHERE [ContactorPSN] IS NOT NULL;
GO

-- ── 4. PM History ────────────────────────────────────────────
IF OBJECT_ID('dbo.tbl_ContactorHistory','U') IS NULL
CREATE TABLE [dbo].[tbl_ContactorHistory] (
    [HistID]        int          IDENTITY(1,1) NOT NULL CONSTRAINT PK_CHistory PRIMARY KEY,
    [ContactorID]   nvarchar(50) NULL,
    [ContactorName] nvarchar(50) NULL,
    [ContactorRef]  nvarchar(50) NULL,
    [ContactorPSN]  nvarchar(50) NOT NULL,
    [Counted]       int          NULL DEFAULT 0,   -- counter value at time of PM
    [PMDate]        datetime     NULL DEFAULT GETDATE(),
    [PMBy]          nvarchar(50) NULL,
    [LocationID]    nvarchar(50) NOT NULL,
    CONSTRAINT FK_CHistory_Loc FOREIGN KEY (LocationID) REFERENCES tbl_ContactorLocation(LocationID)
);
CREATE NONCLUSTERED INDEX IX_CHistory_PSN ON tbl_ContactorHistory(ContactorPSN);
CREATE NONCLUSTERED INDEX IX_CHistory_Loc ON tbl_ContactorHistory(LocationID);
GO

-- ── 5. Layout Positions (NEW) ────────────────────────────────
--    LayoutType  | LayoutKey              | ParentKey
--    ------------|------------------------|------------------
--    'line'      | LineName               | '' (empty)
--    'station'   | StationName            | LineName
--    'panel'     | ContactorPSN           | LocationID
IF OBJECT_ID('dbo.tbl_ContactorLayout','U') IS NULL
BEGIN
    CREATE TABLE [dbo].[tbl_ContactorLayout] (
        [ID]         int           IDENTITY(1,1) NOT NULL
                                   CONSTRAINT PK_CLayout PRIMARY KEY,
        [LayoutType] nvarchar(20)  NOT NULL,
        [LayoutKey]  nvarchar(200) NOT NULL,
        [ParentKey]  nvarchar(200) NOT NULL CONSTRAINT DF_CLayout_Parent DEFAULT '',
        [PosX]       int           NOT NULL CONSTRAINT DF_CLayout_X DEFAULT 50,
        [PosY]       int           NOT NULL CONSTRAINT DF_CLayout_Y DEFAULT 50,
        [SortOrder]  int           NOT NULL CONSTRAINT DF_CLayout_Sort DEFAULT 0,
        [UpdatedBy]  nvarchar(100) NULL,
        [UpdatedAt]  datetime      NOT NULL CONSTRAINT DF_CLayout_At DEFAULT GETDATE(),
        CONSTRAINT UK_CLayout UNIQUE (LayoutType, LayoutKey, ParentKey)
    );
    CREATE NONCLUSTERED INDEX IX_CLayout_TP
        ON [dbo].[tbl_ContactorLayout] (LayoutType, ParentKey);
    PRINT 'Created tbl_ContactorLayout';
END ELSE PRINT 'tbl_ContactorLayout already exists';
GO

-- ── 6. Upsert stored procedure ──────────────────────────────
IF OBJECT_ID('dbo.usp_UpsertLayout','P') IS NOT NULL DROP PROCEDURE dbo.usp_UpsertLayout;
GO
CREATE PROCEDURE [dbo].[usp_UpsertLayout]
    @Type  nvarchar(20),  @Key   nvarchar(200),
    @Parent nvarchar(200), @X    int,  @Y int,
    @Sort  int,            @By   nvarchar(100)
AS
BEGIN
    SET NOCOUNT ON;
    MERGE [dbo].[tbl_ContactorLayout] AS t
    USING (SELECT @Type,@Key,@Parent,@X,@Y,@Sort,@By,GETDATE())
          AS s(LayoutType,LayoutKey,ParentKey,PosX,PosY,SortOrder,UpdatedBy,UpdatedAt)
    ON (t.LayoutType=s.LayoutType AND t.LayoutKey=s.LayoutKey AND t.ParentKey=s.ParentKey)
    WHEN MATCHED THEN
        UPDATE SET PosX=s.PosX,PosY=s.PosY,SortOrder=s.SortOrder,
                   UpdatedBy=s.UpdatedBy,UpdatedAt=s.UpdatedAt
    WHEN NOT MATCHED THEN
        INSERT (LayoutType,LayoutKey,ParentKey,PosX,PosY,SortOrder,UpdatedBy,UpdatedAt)
        VALUES (s.LayoutType,s.LayoutKey,s.ParentKey,s.PosX,s.PosY,s.SortOrder,s.UpdatedBy,s.UpdatedAt);
END
GO

-- ── 7. Verify ────────────────────────────────────────────────
SELECT t.TABLE_NAME, COUNT(c.COLUMN_NAME) Cols
FROM   INFORMATION_SCHEMA.TABLES t
JOIN   INFORMATION_SCHEMA.COLUMNS c ON c.TABLE_NAME=t.TABLE_NAME
WHERE  t.TABLE_NAME IN ('tbl_ContactorCounter','tbl_ContactorHistory',
       'tbl_ContactorLocation','tbl_ContactorType','tbl_ContactorLayout')
GROUP  BY t.TABLE_NAME ORDER BY t.TABLE_NAME;
GO
