-- ============================================================================
-- File: 06_StoredProcedures_GST_FIFO.sql
-- Core T-SQL Stored Procedures for Vets Call ASP.NET WebForms Backend
-- ============================================================================
USE VetsCallDB;
GO

-- 1. Google-Style Single-Box Client & Patient Search
CREATE OR ALTER PROCEDURE dbo.usp_SearchClientsPatients_GoogleStyle
    @ClinicID   INT = NULL, -- NULL searches across all clinics
    @Query      NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Pattern NVARCHAR(210) = '%' + LTRIM(RTRIM(@Query)) + '%';

    SELECT TOP 50
        c.ClientID,
        c.ClientCode,
        CONCAT(c.FirstName, ' ', ISNULL(c.LastName, '')) AS ClientName,
        c.PhonePrimary,
        c.Email,
        c.CurrentBalance,
        p.PatientID,
        p.PatientCode,
        p.PatientName,
        s.SpeciesName,
        b.BreedName,
        p.MicrochipID,
        p.PhotoPath,
        cl.ClinicName
    FROM dbo.Clients c
    INNER JOIN dbo.Clinics cl ON cl.ClinicID = c.HomeClinicID
    LEFT JOIN dbo.Patients p ON p.ClientID = c.ClientID AND p.IsActive = 1
    LEFT JOIN dbo.MasterSpecies s ON s.SpeciesID = p.SpeciesID
    LEFT JOIN dbo.MasterBreeds b ON b.BreedID = p.BreedID
    WHERE c.IsActive = 1
      AND (@ClinicID IS NULL OR c.HomeClinicID = @ClinicID)
      AND (
          c.FirstName LIKE @Pattern OR
          c.LastName LIKE @Pattern OR
          c.PhonePrimary LIKE @Pattern OR
          c.Email LIKE @Pattern OR
          c.ClientCode LIKE @Pattern OR
          p.PatientName LIKE @Pattern OR
          p.PatientCode LIKE @Pattern OR
          p.MicrochipID LIKE @Pattern OR
          p.RabiesTagNo LIKE @Pattern OR
          s.SpeciesName LIKE @Pattern OR
          EXISTS (
              SELECT 1 FROM dbo.PatientCaseNumbers cn
              WHERE cn.PatientID = p.PatientID AND cn.CaseNumber LIKE @Pattern
          )
      )
    ORDER BY c.FirstName, p.PatientName;
END
GO

-- 2. Thread-Safe Financial Year GST Invoice Number Generator
CREATE OR ALTER PROCEDURE dbo.usp_GetNextInvoiceNumber
    @ClinicID        INT,
    @FinancialYear   CHAR(7),       -- e.g. '2026-27'
    @InvoiceCategory CHAR(7),       -- 'SERVICE' or 'GOODS'
    @NextNumber      NVARCHAR(40) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Prefix NVARCHAR(20), @Seq INT;

    SELECT @Prefix = CASE WHEN @InvoiceCategory = 'SERVICE' THEN ServiceInvoicePrefix ELSE GoodsInvoicePrefix END
    FROM dbo.Clinics WHERE ClinicID = @ClinicID;

    MERGE dbo.InvoiceSequences WITH (HOLDLOCK, UPDLOCK) AS target
    USING (SELECT @ClinicID AS ClinicID, @FinancialYear AS FY, @InvoiceCategory AS Cat) AS src
    ON target.ClinicID = src.ClinicID AND target.FinancialYear = src.FY AND target.InvoiceCategory = src.Cat
    WHEN MATCHED THEN
        UPDATE SET LastNumber = target.LastNumber + 1
    WHEN NOT MATCHED THEN
        INSERT (ClinicID, FinancialYear, InvoiceCategory, LastNumber) VALUES (@ClinicID, @FinancialYear, @InvoiceCategory, 1);

    SELECT @Seq = LastNumber
    FROM dbo.InvoiceSequences
    WHERE ClinicID = @ClinicID AND FinancialYear = @FinancialYear AND InvoiceCategory = @InvoiceCategory;

    SET @NextNumber = CONCAT(@Prefix, '/', @FinancialYear, '/', RIGHT('0000' + CAST(@Seq AS VARCHAR(10)), 4));
END
GO

-- 3. FIFO / Earliest-Expiry Stock Dispensing Procedure
CREATE OR ALTER PROCEDURE dbo.usp_DispenseStockFIFO
    @ClinicID       INT,
    @ItemID         INT,
    @QtyRequired    DECIMAL(12,2),
    @ReferenceDoc   NVARCHAR(60),
    @UserID         INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Remaining DECIMAL(12,2) = @QtyRequired;
    DECLARE @BatchID BIGINT, @QtyOnHand DECIMAL(12,2), @UnitCost DECIMAL(12,2), @Take DECIMAL(12,2);

    DECLARE @Available DECIMAL(12,2) = (
        SELECT ISNULL(SUM(QtyOnHand), 0)
        FROM dbo.StockBatches
        WHERE ClinicID = @ClinicID AND ItemID = @ItemID AND QtyOnHand > 0 AND ExpiryDate >= CAST(GETDATE() AS DATE)
    );

    IF @Available < @QtyRequired
    BEGIN
        RAISERROR('Insufficient unexpired FIFO stock on hand.', 16, 1);
        RETURN;
    END

    DECLARE batch_cursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT BatchID, QtyOnHand, PurchaseCost
        FROM dbo.StockBatches WITH (UPDLOCK, ROWLOCK)
        WHERE ClinicID = @ClinicID AND ItemID = @ItemID AND QtyOnHand > 0 AND ExpiryDate >= CAST(GETDATE() AS DATE)
        ORDER BY ExpiryDate ASC, ReceivedDate ASC;

    OPEN batch_cursor;
    FETCH NEXT FROM batch_cursor INTO @BatchID, @QtyOnHand, @UnitCost;

    WHILE @@FETCH_STATUS = 0 AND @Remaining > 0
    BEGIN
        SET @Take = CASE WHEN @QtyOnHand >= @Remaining THEN @Remaining ELSE @QtyOnHand END;

        UPDATE dbo.StockBatches
        SET QtyOnHand = QtyOnHand - @Take
        WHERE BatchID = @BatchID;

        INSERT INTO dbo.StockTransactions (ClinicID, ItemID, BatchID, TxnType, QtyDelta, UnitCost, ReferenceDoc, CreatedBy)
        VALUES (@ClinicID, @ItemID, @BatchID, 'SALE', -@Take, @UnitCost, @ReferenceDoc, @UserID);

        SET @Remaining = @Remaining - @Take;
        FETCH NEXT FROM batch_cursor INTO @BatchID, @QtyOnHand, @UnitCost;
    END

    CLOSE batch_cursor;
    DEALLOCATE batch_cursor;
END
GO

-- 4. Executive Clinic Performance Dashboard KPIs
CREATE OR ALTER PROCEDURE dbo.usp_GetClinicPerformanceDashboard
    @ClinicID   INT = NULL,
    @FromDate   DATE,
    @ToDate     DATE
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        (SELECT COUNT(*) FROM dbo.Clients WHERE (@ClinicID IS NULL OR HomeClinicID = @ClinicID) AND CAST(CreatedAt AS DATE) BETWEEN @FromDate AND @ToDate) AS NewClients,
        (SELECT COUNT(*) FROM dbo.Patients WHERE (@ClinicID IS NULL OR HomeClinicID = @ClinicID) AND CAST(CreatedAt AS DATE) BETWEEN @FromDate AND @ToDate) AS NewPatients,
        (SELECT COUNT(*) FROM dbo.Appointments WHERE (@ClinicID IS NULL OR ClinicID = @ClinicID) AND CAST(StartDateTime AS DATE) BETWEEN @FromDate AND @ToDate AND Status <> 'CANCELLED') AS TotalAppointments,
        (SELECT COUNT(*) FROM dbo.Admissions WHERE (@ClinicID IS NULL OR ClinicID = @ClinicID) AND ActualDischargeAt IS NULL) AS ActiveInPatients,
        (SELECT ISNULL(SUM(GrandTotal), 0) FROM dbo.Invoices WHERE (@ClinicID IS NULL OR ClinicID = @ClinicID) AND IsCancelled = 0 AND InvoiceCategory = 'SERVICE' AND CAST(InvoiceDate AS DATE) BETWEEN @FromDate AND @ToDate) AS ServicesRevenue,
        (SELECT ISNULL(SUM(GrandTotal), 0) FROM dbo.Invoices WHERE (@ClinicID IS NULL OR ClinicID = @ClinicID) AND IsCancelled = 0 AND InvoiceCategory = 'GOODS' AND CAST(InvoiceDate AS DATE) BETWEEN @FromDate AND @ToDate) AS GoodsRevenue,
        (SELECT ISNULL(SUM(Amount), 0) FROM dbo.Payments WHERE (@ClinicID IS NULL OR ClinicID = @ClinicID) AND CAST(PaymentDate AS DATE) BETWEEN @FromDate AND @ToDate) AS TotalCollected,
        (SELECT COUNT(*) FROM dbo.PatientReminders WHERE (@ClinicID IS NULL OR ClinicID = @ClinicID) AND Status IN ('DUE','OVERDUE') AND DueDate <= DATEADD(DAY, 30, CAST(GETDATE() AS DATE))) AS VaccinesDueNext30Days;
END
GO