-- ============================================================================
-- File: 09_All_Stored_Procedures.sql
-- Software: Vets Call Enterprise (MS SQL Server 2019/2022)
-- All 42 additional production Stored Procedures (total 46 with file 06)
-- ============================================================================
USE VetsCallDB;
GO

-- ===== MODULE 1: CLIENTS & PATIENTS =====
CREATE OR ALTER PROCEDURE dbo.usp_UpsertClient
    @ClientID INT = NULL, @HomeClinicID INT, @Title NVARCHAR(15) = 'Mr',
    @FirstName NVARCHAR(100), @LastName NVARCHAR(100) = NULL, @PhonePrimary NVARCHAR(30),
    @Email NVARCHAR(150) = NULL, @Gstin NVARCHAR(20) = NULL, @City NVARCHAR(100) = NULL,
    @OutClientID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @ClientID IS NULL OR @ClientID = 0
    BEGIN
        INSERT INTO dbo.Clients (HomeClinicID, ClientCode, Title, FirstName, LastName, PhonePrimary, Email, GSTIN, City)
        VALUES (@HomeClinicID, CONCAT('CL-', FORMAT(GETUTCDATE(),'yyMMddHHmmss')), @Title, @FirstName, @LastName, @PhonePrimary, @Email, @Gstin, @City);
        SET @OutClientID = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE dbo.Clients SET Title=@Title, FirstName=@FirstName, LastName=@LastName,
            PhonePrimary=@PhonePrimary, Email=@Email, GSTIN=@Gstin, City=@City
        WHERE ClientID=@ClientID;
        SET @OutClientID = @ClientID;
    END
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_UpsertPatient
    @PatientID INT = NULL, @ClientID INT, @HomeClinicID INT, @PatientName NVARCHAR(100),
    @SpeciesID INT, @BreedID INT = NULL, @Gender NVARCHAR(20), @WeightKg DECIMAL(8,2) = 0,
    @OutPatientID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF @PatientID IS NULL OR @PatientID = 0
    BEGIN
        INSERT INTO dbo.Patients (ClientID, HomeClinicID, PatientCode, PatientName, SpeciesID, BreedID, Gender, CurrentWeightKg)
        VALUES (@ClientID, @HomeClinicID, CONCAT('PT-', FORMAT(GETUTCDATE(),'yyMMddHHmmss')), @PatientName, @SpeciesID, @BreedID, @Gender, @WeightKg);
        SET @OutPatientID = SCOPE_IDENTITY();
        EXEC dbo.usp_AssignDefaultMedicalRecord @PatientID = @OutPatientID, @ClinicID = @HomeClinicID;
    END
    ELSE
    BEGIN
        UPDATE dbo.Patients SET PatientName=@PatientName, SpeciesID=@SpeciesID, BreedID=@BreedID,
            Gender=@Gender, CurrentWeightKg=@WeightKg WHERE PatientID=@PatientID;
        SET @OutPatientID = @PatientID;
    END
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_AssignDefaultMedicalRecord
    @PatientID INT, @ClinicID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.MedicalRecords WHERE PatientID=@PatientID AND RecordName='Common Patient Medical Record')
    BEGIN
        INSERT INTO dbo.MedicalRecords (PatientID, ClinicID, RecordName, CaseStatus)
        VALUES (@PatientID, @ClinicID, 'Common Patient Medical Record', 'ACTIVE');
    END
END
GO

-- ===== MODULE 3: DASHBOARD =====
CREATE OR ALTER PROCEDURE dbo.usp_GetActiveDashboardSummary
    @ClientID INT, @PatientID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.ClientID, CONCAT(c.FirstName,' ',c.LastName) AS ClientName, c.PhonePrimary, c.Email, c.CurrentBalance,
           (SELECT COUNT(*) FROM dbo.Patients WHERE ClientID=@ClientID AND IsActive=1) AS PatientCount,
           (SELECT ISNULL(SUM(CurrentBalance),0) FROM dbo.MembershipCards WHERE ClientID=@ClientID AND IsActive=1) AS MembershipBalance
    FROM dbo.Clients c WHERE c.ClientID=@ClientID;

    SELECT p.PatientID, p.PatientName, s.SpeciesName, b.BreedName, p.Gender, p.CurrentWeightKg, p.PhotoPath
    FROM dbo.Patients p
    LEFT JOIN dbo.MasterSpecies s ON s.SpeciesID=p.SpeciesID
    LEFT JOIN dbo.MasterBreeds b ON b.BreedID=p.BreedID
    WHERE p.PatientID=@PatientID;

    SELECT TOP 5 MedicalRecordID, RecordName, CaseStatus, CreatedAt
    FROM dbo.MedicalRecords WHERE PatientID=@PatientID ORDER BY CreatedAt DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_TransferPatientOwnership
    @PatientID INT, @FromClientID INT, @ToClientID INT, @OwnershipPct DECIMAL(5,2) = 100, @UserID INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Patients SET ClientID=@ToClientID WHERE PatientID=@PatientID AND ClientID=@FromClientID;
    INSERT INTO dbo.PatientOwnershipLog (PatientID, ClientID, OwnershipPct, TransferredFromClientID, ChangedBy)
    VALUES (@PatientID, @ToClientID, @OwnershipPct, @FromClientID, @UserID);
END
GO

-- ===== MODULE 4: APPOINTMENTS =====
CREATE OR ALTER PROCEDURE dbo.usp_CheckSlotAvailability
    @ClinicID INT, @DoctorID INT, @StartDT DATETIME2, @EndDT DATETIME2
AS
BEGIN
    SET NOCOUNT ON;
    SELECT COUNT(*) AS ConflictCount FROM dbo.Appointments
    WHERE ClinicID=@ClinicID AND PrimaryDoctorID=@DoctorID AND Status <> 'CANCELLED'
      AND @StartDT < EndDateTime AND @EndDT > StartDateTime;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_BookAppointment
    @ClinicID INT, @ClientID INT, @PatientID INT, @DoctorID INT,
    @TypeID INT = NULL, @StartDT DATETIME2, @EndDT DATETIME2, @Reason NVARCHAR(300), @CreatedBy INT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Appointments (ClinicID, ClientID, PatientID, PrimaryDoctorID, AppointmentTypeID, StartDateTime, EndDateTime, ReasonForVisit, Status, CreatedBy)
    VALUES (@ClinicID, @ClientID, @PatientID, @DoctorID, @TypeID, @StartDT, @EndDT, @Reason, 'BOOKED', @CreatedBy);
    SELECT SCOPE_IDENTITY() AS AppointmentID;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetPendingReminderQueue
    @ClinicID INT, @DaysAhead INT = 1
AS
BEGIN
    SET NOCOUNT ON;
    SELECT a.AppointmentID, a.StartDateTime, c.FirstName, c.PhonePrimary, c.Email, p.PatientName, a.ReasonForVisit
    FROM dbo.Appointments a
    INNER JOIN dbo.Clients c ON c.ClientID=a.ClientID
    INNER JOIN dbo.Patients p ON p.PatientID=a.PatientID
    WHERE a.ClinicID=@ClinicID AND a.Status='BOOKED'
      AND CAST(a.StartDateTime AS DATE) = CAST(DATEADD(DAY, @DaysAhead, GETDATE()) AS DATE);
END
GO

-- ===== MODULE 5: WAITING LIST =====
CREATE OR ALTER PROCEDURE dbo.usp_GetWaitingListByClinic
    @ClinicID INT, @VisitDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @VisitDate IS NULL SET @VisitDate = CAST(GETDATE() AS DATE);
    SELECT a.AppointmentID, a.StartDateTime, a.Status, a.IsCartReady,
           p.PatientName, p.PhotoPath, CONCAT(c.FirstName,' ',c.LastName) AS ClientName,
           a.ReasonForVisit, DATEDIFF(MINUTE, a.CheckInAt, SYSUTCDATETIME()) AS WaitMinutes
    FROM dbo.Appointments a
    INNER JOIN dbo.Patients p ON p.PatientID=a.PatientID
    INNER JOIN dbo.Clients c ON c.ClientID=a.ClientID
    WHERE a.ClinicID=@ClinicID AND CAST(a.StartDateTime AS DATE)=@VisitDate
    ORDER BY a.StartDateTime ASC;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_ToggleCartReadyFlag
    @AppointmentID INT, @ClinicID INT, @UserID INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Appointments SET IsCartReady = CASE WHEN IsCartReady=1 THEN 0 ELSE 1 END
    WHERE AppointmentID=@AppointmentID AND ClinicID=@ClinicID;
    INSERT INTO dbo.WaitingListLogs (AppointmentID, ClinicID, NewStatus, IsCartReady, ChangedBy)
    SELECT AppointmentID, ClinicID, Status, IsCartReady, @UserID FROM dbo.Appointments WHERE AppointmentID=@AppointmentID;
END
GO

-- ===== MODULE 6: RBAC =====
CREATE OR ALTER PROCEDURE dbo.usp_GetUserAllowedMenus
    @UserID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT DISTINCT m.MenuID, m.MenuKey, m.DisplayName, m.PageUrl, m.ParentMenuID, m.SortOrder,
           rp.CanView, rp.CanAdd, rp.CanEdit, rp.CanDelete, rp.CanApprove
    FROM dbo.Users u
    INNER JOIN dbo.RolePermissions rp ON rp.RoleID=u.PrimaryRoleID
    INNER JOIN dbo.AppMenus m ON m.MenuID=rp.MenuID
    WHERE u.UserID=@UserID AND rp.CanView=1 AND m.IsActive=1
    ORDER BY m.SortOrder;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_CheckUserPermission
    @UserID INT, @MenuKey NVARCHAR(100), @Action NVARCHAR(15) = 'VIEW'
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CASE
        WHEN @Action='VIEW' THEN MAX(CAST(rp.CanView AS INT))
        WHEN @Action='ADD' THEN MAX(CAST(rp.CanAdd AS INT))
        WHEN @Action='EDIT' THEN MAX(CAST(rp.CanEdit AS INT))
        WHEN @Action='DELETE' THEN MAX(CAST(rp.CanDelete AS INT))
        WHEN @Action='APPROVE' THEN MAX(CAST(rp.CanApprove AS INT))
        ELSE 0 END AS IsAllowed
    FROM dbo.Users u
    INNER JOIN dbo.RolePermissions rp ON rp.RoleID=u.PrimaryRoleID
    INNER JOIN dbo.AppMenus m ON m.MenuID=rp.MenuID
    WHERE u.UserID=@UserID AND m.MenuKey=@MenuKey;
END
GO

-- ===== MODULE 7: EMR =====
CREATE OR ALTER PROCEDURE dbo.usp_SaveSoapEntry
    @MedicalRecordID BIGINT, @SectionCode CHAR(1), @ContentText NVARCHAR(MAX),
    @AuthorID INT, @ClinicianID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.MedicalRecords WHERE MedicalRecordID=@MedicalRecordID AND IsLocked=1)
    BEGIN RAISERROR('Medical record is locked after 72 hours.', 16, 1); RETURN; END
    INSERT INTO dbo.SoapEntries (MedicalRecordID, SectionCode, ContentText, AuthorID, ClinicianID)
    VALUES (@MedicalRecordID, @SectionCode, @ContentText, @AuthorID, @ClinicianID);
    SELECT SCOPE_IDENTITY() AS SoapEntryID;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetVitalsTrend
    @PatientID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 30 RecordedAt, WeightKg, TempValue, HeartRateBpm, RespRateRpm, PainScore, Hydration
    FROM dbo.PatientVitals WHERE PatientID=@PatientID ORDER BY RecordedAt ASC;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_LockExpiredMedicalRecords
    @DefaultLockHours INT = 72
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.MedicalRecords SET IsLocked=1, LockedAt=SYSUTCDATETIME()
    WHERE IsLocked=0 AND DATEDIFF(HOUR, CreatedAt, SYSUTCDATETIME()) >= @DefaultLockHours;
END
GO

-- ===== MODULE 8: PLAN & BILLING =====
CREATE OR ALTER PROCEDURE dbo.usp_ConvertPlanToCart
    @PlanID BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.TreatmentPlans SET PlanStatus='CART' WHERE PlanID=@PlanID;
    UPDATE dbo.TreatmentPlanItems SET ItemStatus='CARTED' WHERE PlanID=@PlanID AND ItemStatus='ACTIVE';
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_ApplyDiscountsAndTotals
    @PlanID BIGINT, @ExtraDiscPct DECIMAL(5,2) = 0
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.TreatmentPlanItems
    SET DiscountPct = CASE WHEN @ExtraDiscPct > 0 THEN @ExtraDiscPct ELSE DiscountPct END,
        LineTotal = ((Quantity * UnitFee) + ServiceFee) * (1 - (CASE WHEN @ExtraDiscPct > 0 THEN @ExtraDiscPct ELSE DiscountPct END / 100.0))
    WHERE PlanID=@PlanID;
    UPDATE p SET TotalAmount = ISNULL((SELECT SUM(LineTotal) FROM dbo.TreatmentPlanItems WHERE PlanID=@PlanID),0)
    FROM dbo.TreatmentPlans p WHERE p.PlanID=@PlanID;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_RecordMultiTenderPayment
    @ClinicID INT, @ClientID INT, @InvoiceID BIGINT, @PaymentMode NVARCHAR(30),
    @Amount DECIMAL(12,2), @RefNo NVARCHAR(60) = NULL, @UserID INT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Payments (ClinicID, ClientID, InvoiceID, PaymentMode, Amount, ReferenceNo, ReceivedBy)
    VALUES (@ClinicID, @ClientID, @InvoiceID, @PaymentMode, @Amount, @RefNo, @UserID);
    UPDATE dbo.Invoices
    SET PaidAmount = PaidAmount + @Amount,
        PaymentStatus = CASE WHEN PaidAmount + @Amount >= GrandTotal THEN 'PAID' ELSE 'PARTIAL' END
    WHERE InvoiceID=@InvoiceID;
    INSERT INTO dbo.ClientLedger (ClinicID, ClientID, EntryType, RefDocNo, CreditAmount)
    VALUES (@ClinicID, @ClientID, 'PAYMENT', @RefNo, @Amount);
END
GO

-- ===== MODULE 9: GST SPLIT =====
CREATE OR ALTER PROCEDURE dbo.usp_GenerateGSTSplitInvoice
    @ClinicID INT, @ClientID INT, @PatientID INT, @FinancialYear CHAR(7),
    @PlanID BIGINT, @IsInterState BIT = 0, @UserID INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @SrvNo NVARCHAR(40), @GdsNo NVARCHAR(40), @Grp UNIQUEIDENTIFIER = NEWID();
    EXEC dbo.usp_GetNextInvoiceNumber @ClinicID, @FinancialYear, 'SERVICE', @SrvNo OUTPUT;
    EXEC dbo.usp_GetNextInvoiceNumber @ClinicID, @FinancialYear, 'GOODS', @GdsNo OUTPUT;
    INSERT INTO dbo.Invoices (ClinicID, ClientID, PatientID, InvoiceNumber, InvoiceCategory, ParentCheckoutGroup, CreatedBy)
    VALUES (@ClinicID, @ClientID, @PatientID, @SrvNo, 'SERVICE', @Grp, @UserID),
           (@ClinicID, @ClientID, @PatientID, @GdsNo, 'GOODS', @Grp, @UserID);
    SELECT @Grp AS CheckoutGroup, @SrvNo AS ServiceInvoiceNo, @GdsNo AS GoodsInvoiceNo;
END
GO

-- ===== MODULE 10: FORMULARY =====
CREATE OR ALTER PROCEDURE dbo.usp_CalculateDrugDosage
    @ItemID INT, @SpeciesID INT, @WeightKg DECIMAL(8,2), @Route NVARCHAR(30) = 'ORAL'
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 1 r.DefaultDoseMgPerKg, r.MinDoseMgPerKg, r.MaxDoseMgPerKg,
           ROUND(@WeightKg * r.DefaultDoseMgPerKg, 2) AS CalculatedMg,
           r.StrengthMgPerUnit,
           ROUND((@WeightKg * r.DefaultDoseMgPerKg) / NULLIF(r.StrengthMgPerUnit, 0), 2) AS UnitsPerDose,
           r.FrequencyText, r.Directions
    FROM dbo.FormularyRules r
    WHERE r.ItemID=@ItemID AND (r.SpeciesID=@SpeciesID OR r.SpeciesID IS NULL) AND r.Route=@Route;
END
GO

-- ===== MODULE 11: LABS =====
CREATE OR ALTER PROCEDURE dbo.usp_CreateLabOrderWithReqId
    @ClinicID INT, @MedicalRecordID BIGINT, @PatientID INT, @ItemID INT, @OrderedBy INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ReqId NVARCHAR(40) = CONCAT('REQ-', FORMAT(GETUTCDATE(),'yyMMddHHmmss'), '-', @PatientID);
    INSERT INTO dbo.LabOrders (ClinicID, MedicalRecordID, PatientID, ItemID, RequisitionId, OrderedBy, Status)
    VALUES (@ClinicID, @MedicalRecordID, @PatientID, @ItemID, @ReqId, @OrderedBy, 'PENDING');
    SELECT SCOPE_IDENTITY() AS LabOrderID, @ReqId AS RequisitionId;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_ApproveAndPostLabReport
    @LabOrderID BIGINT, @ApprovedBy INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.LabOrders SET Status='APPROVED', ApprovedBy=@ApprovedBy, ApprovedAt=SYSUTCDATETIME()
    WHERE LabOrderID=@LabOrderID;
END
GO

-- ===== MODULE 12: COMMUNICATION =====
CREATE OR ALTER PROCEDURE dbo.usp_GetUnreadAlertsForUser
    @UserID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT m.StaffMsgID, m.Subject, m.BodyText, m.Priority, m.ActionRequired, m.CreatedAt, u.FullName AS SenderName
    FROM dbo.StaffMessageRecipients r
    INNER JOIN dbo.StaffMessages m ON m.StaffMsgID=r.StaffMsgID
    INNER JOIN dbo.Users u ON u.UserID=m.SenderID
    WHERE r.RecipientUserID=@UserID AND r.IsRead=0
    ORDER BY m.CreatedAt DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_PostMessageWithAudit
    @ClinicID INT, @SenderID INT, @BodyText NVARCHAR(MAX), @Priority NVARCHAR(20) = 'NORMAL', @IsPublic BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.StaffMessages (ClinicID, SenderID, BodyText, Priority, IsPublic)
    VALUES (@ClinicID, @SenderID, @BodyText, @Priority, @IsPublic);
    INSERT INTO dbo.AuditLogs (ClinicID, UserID, ActionType, EntityName, Details)
    VALUES (@ClinicID, @SenderID, 'POST_MSG', 'StaffMessages', LEFT(@BodyText, 200));
END
GO

-- ===== MODULE 14: VACCINES & COMPLIANCE =====
CREATE OR ALTER PROCEDURE dbo.usp_CreateVaccineBoosterReminder
    @ClinicID INT, @ClientID INT, @PatientID INT, @ItemID INT, @GivenDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.PatientReminders (ClinicID, ClientID, PatientID, ItemID, DueDate, Status)
    SELECT @ClinicID, @ClientID, @PatientID, ISNULL(BoosterItemID, ItemID), DATEADD(DAY, DueAfterDays, @GivenDate), 'DUE'
    FROM dbo.VaccineRules WHERE ItemID=@ItemID AND IsActive=1 AND SelfReminding=1;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetComplianceDueList
    @ClinicID INT, @FromDate DATE, @ToDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT r.ReminderID, p.PatientName, CONCAT(c.FirstName,' ',c.LastName) AS ClientName,
           c.PhonePrimary, c.Email, g.ItemName AS VaccineName, r.DueDate, r.Status
    FROM dbo.PatientReminders r
    INNER JOIN dbo.Patients p ON p.PatientID=r.PatientID
    INNER JOIN dbo.Clients c ON c.ClientID=r.ClientID
    INNER JOIN dbo.GoodsServices g ON g.ItemID=r.ItemID
    WHERE r.ClinicID=@ClinicID AND r.DueDate BETWEEN @FromDate AND @ToDate
    ORDER BY r.DueDate ASC;
END
GO

-- ===== MODULE 15: CONFIG =====
CREATE OR ALTER PROCEDURE dbo.usp_GetClinicConfig
    @ClinicID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT ParamKey, ParamValue, ParamGroup FROM dbo.ClinicParameters WHERE ClinicID=@ClinicID;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_SaveClinicParameter
    @ClinicID INT, @ParamKey NVARCHAR(80), @ParamValue NVARCHAR(500), @ParamGroup NVARCHAR(40) = 'GENERAL'
AS
BEGIN
    SET NOCOUNT ON;
    MERGE dbo.ClinicParameters AS t USING (SELECT @ClinicID AS C, @ParamKey AS K) AS s
    ON t.ClinicID=s.C AND t.ParamKey=s.K
    WHEN MATCHED THEN UPDATE SET ParamValue=@ParamValue
    WHEN NOT MATCHED THEN INSERT (ClinicID, ParamKey, ParamValue, ParamGroup) VALUES (@ClinicID, @ParamKey, @ParamValue, @ParamGroup);
END
GO

-- ===== MODULE 16: FINANCE =====
CREATE OR ALTER PROCEDURE dbo.usp_ReconcileShiftPayments
    @ClinicID INT, @ShiftDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT PaymentMode, COUNT(*) AS TxnCount, SUM(Amount) AS TotalCollected
    FROM dbo.Payments WHERE ClinicID=@ClinicID AND CAST(PaymentDate AS DATE)=@ShiftDate
    GROUP BY PaymentMode;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_GenerateOverdueInterestDebitNotes
    @ClinicID INT, @InterestPct DECIMAL(5,2) = 2.0, @OverdueDays INT = 30
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.DebitNotes (ClinicID, ClientID, DebitNoteNo, Amount, Reason)
    SELECT @ClinicID, ClientID, CONCAT('DN-', FORMAT(GETUTCDATE(),'yyMMdd'), '-', InvoiceID),
           ROUND((GrandTotal - PaidAmount) * (@InterestPct / 100.0), 2),
           'Auto-generated overdue invoice interest'
    FROM dbo.Invoices
    WHERE ClinicID=@ClinicID AND IsCancelled=0 AND PaymentStatus <> 'PAID'
      AND DATEDIFF(DAY, InvoiceDate, GETDATE()) >= @OverdueDays;
END
GO

-- ===== MODULE 17: INVENTORY & GRN =====
CREATE OR ALTER PROCEDURE dbo.usp_ReceiveGRNBatch
    @ClinicID INT, @GrnID BIGINT, @ItemID INT, @BatchNo NVARCHAR(60),
    @ExpiryDate DATE, @Qty DECIMAL(12,2), @UnitCost DECIMAL(12,2), @Mrp DECIMAL(12,2), @UserID INT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.GrnItems (GrnID, ItemID, BatchNumber, ExpiryDate, ReceivedQty, UnitCost, MrpPrice)
    VALUES (@GrnID, @ItemID, @BatchNo, @ExpiryDate, @Qty, @UnitCost, @Mrp);
    INSERT INTO dbo.StockBatches (ClinicID, ItemID, BatchNumber, ExpiryDate, QtyOnHand, PurchaseCost, MrpPrice)
    VALUES (@ClinicID, @ItemID, @BatchNo, @ExpiryDate, @Qty, @UnitCost, @Mrp);
    INSERT INTO dbo.StockTransactions (ClinicID, ItemID, TxnType, QtyDelta, UnitCost, ReferenceDoc, CreatedBy)
    VALUES (@ClinicID, @ItemID, 'GRN', @Qty, @UnitCost, CONCAT('GRN-', @GrnID), @UserID);
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_GenerateAutoBuyList
    @ClinicID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT g.ItemID, g.ItemName, ISNULL(SUM(b.QtyOnHand),0) AS OnHandQty, g.ThresholdQty, g.ReorderQty
    FROM dbo.GoodsServices g
    LEFT JOIN dbo.StockBatches b ON b.ItemID=g.ItemID AND b.ClinicID=@ClinicID AND b.QtyOnHand>0
    WHERE g.IsInventoryTracked=1
    GROUP BY g.ItemID, g.ItemName, g.ThresholdQty, g.ReorderQty
    HAVING ISNULL(SUM(b.QtyOnHand),0) <= g.ThresholdQty;
END
GO

-- ===== MODULE 18: CENTRAL WAREHOUSE =====
CREATE OR ALTER PROCEDURE dbo.usp_DispatchFromWarehouse
    @WarehouseID INT, @ToClinicID INT, @PoID BIGINT, @PartnerID INT, @AwB NVARCHAR(80), @UserID INT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.WarehouseDispatches (WarehouseID, ToClinicID, PoID, PartnerID, CourierAwB, DispatchedBy)
    VALUES (@WarehouseID, @ToClinicID, @PoID, @PartnerID, @AwB, @UserID);
    SELECT SCOPE_IDENTITY() AS DispatchID;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_ProcessClinicTransfer
    @TrID BIGINT, @AcceptedQty DECIMAL(12,2), @UserID INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.TransferRequests SET AcceptedQty=@AcceptedQty, Status='ACCEPTED' WHERE TrID=@TrID;
END
GO

-- ===== MODULE 19: ADMISSIONS & IPD =====
CREATE OR ALTER PROCEDURE dbo.usp_CheckCageAvailability120Days
    @ClinicID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.CageID, c.CageNumber, c.CageStatus, w.WardName, a.ExpectedDischarge
    FROM dbo.Cages c
    INNER JOIN dbo.Wards w ON w.WardID=c.WardID
    LEFT JOIN dbo.Admissions a ON a.CageID=c.CageID AND a.ActualDischargeAt IS NULL
    WHERE w.ClinicID=@ClinicID;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_CompleteFlowCellAndCartFee
    @FlowEntryID BIGINT, @RecordedValue NVARCHAR(200), @UserID INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.InpatientFlowEntries
    SET CellStatus='DONE', RecordedValue=@RecordedValue, RecordedBy=@UserID, RecordedAt=SYSUTCDATETIME()
    WHERE FlowEntryID=@FlowEntryID;
END
GO

-- ===== MODULE 20: MEMBERSHIP =====
CREATE OR ALTER PROCEDURE dbo.usp_TopUpMembershipCard
    @CardID INT, @Amount DECIMAL(12,2), @UserID INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.MembershipCards SET CurrentBalance = CurrentBalance + @Amount WHERE CardID=@CardID;
    INSERT INTO dbo.MembershipCardTransactions (CardID, TxnType, Amount, Remarks, CreatedBy)
    VALUES (@CardID, 'TOPUP', @Amount, 'Counter Top-Up', @UserID);
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_RedeemMembershipCard
    @CardID INT, @Amount DECIMAL(12,2), @InvoiceID BIGINT, @UserID INT
AS
BEGIN
    SET NOCOUNT ON;
    IF (SELECT CurrentBalance FROM dbo.MembershipCards WHERE CardID=@CardID) < @Amount
    BEGIN RAISERROR('Insufficient membership card balance.', 16, 1); RETURN; END
    UPDATE dbo.MembershipCards SET CurrentBalance = CurrentBalance - @Amount WHERE CardID=@CardID;
    INSERT INTO dbo.MembershipCardTransactions (CardID, TxnType, Amount, InvoiceID, Remarks, CreatedBy)
    VALUES (@CardID, 'REDEEM', @Amount, @InvoiceID, 'Invoice Redemption', @UserID);
END
GO

-- ===== MODULE 21: CLIENT PORTAL =====
CREATE OR ALTER PROCEDURE dbo.usp_GetClientPortalSummary
    @ClientID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.PatientID, p.PatientName, s.SpeciesName, b.BreedName, p.PhotoPath
    FROM dbo.Patients p
    LEFT JOIN dbo.MasterSpecies s ON s.SpeciesID=p.SpeciesID
    LEFT JOIN dbo.MasterBreeds b ON b.BreedID=p.BreedID
    WHERE p.ClientID=@ClientID AND p.IsActive=1;

    SELECT TOP 10 InvoiceID, InvoiceNumber, InvoiceDate, GrandTotal, PaidAmount, PaymentStatus
    FROM dbo.Invoices WHERE ClientID=@ClientID AND IsCancelled=0 ORDER BY InvoiceDate DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_ValidateAutoLoginToken
    @TokenHash NVARCHAR(128)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT ClientID, RedirectPath FROM dbo.PortalAutoLoginTokens
    WHERE TokenHash=@TokenHash AND ExpiresAt > SYSUTCDATETIME() AND UsedAt IS NULL;
END
GO

-- ===== MODULE 22: BI REPORTS =====
CREATE OR ALTER PROCEDURE dbo.usp_GetFinancialSnapshot
    @ClinicID INT = NULL, @FromDate DATE, @ToDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        (SELECT COUNT(*) FROM dbo.Clients WHERE (@ClinicID IS NULL OR HomeClinicID=@ClinicID) AND CAST(CreatedAt AS DATE) BETWEEN @FromDate AND @ToDate) AS NewClients,
        (SELECT COUNT(*) FROM dbo.Patients WHERE (@ClinicID IS NULL OR HomeClinicID=@ClinicID) AND CAST(CreatedAt AS DATE) BETWEEN @FromDate AND @ToDate) AS NewPatients,
        (SELECT COUNT(*) FROM dbo.Invoices WHERE (@ClinicID IS NULL OR ClinicID=@ClinicID) AND IsCancelled=0 AND CAST(InvoiceDate AS DATE) BETWEEN @FromDate AND @ToDate) AS InvoiceCount,
        (SELECT ISNULL(SUM(GrandTotal),0) FROM dbo.Invoices WHERE (@ClinicID IS NULL OR ClinicID=@ClinicID) AND IsCancelled=0 AND CAST(InvoiceDate AS DATE) BETWEEN @FromDate AND @ToDate) AS GrossBilled,
        (SELECT ISNULL(SUM(Amount),0) FROM dbo.Payments WHERE (@ClinicID IS NULL OR ClinicID=@ClinicID) AND CAST(PaymentDate AS DATE) BETWEEN @FromDate AND @ToDate) AS PaymentsCollected;
END
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetArAgeingReport
    @ClinicID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.ClientID, CONCAT(c.FirstName,' ',c.LastName) AS ClientName,
           SUM(CASE WHEN DATEDIFF(DAY,i.InvoiceDate,GETDATE()) <= 30 THEN (i.GrandTotal-i.PaidAmount) ELSE 0 END) AS Days0_30,
           SUM(CASE WHEN DATEDIFF(DAY,i.InvoiceDate,GETDATE()) BETWEEN 31 AND 60 THEN (i.GrandTotal-i.PaidAmount) ELSE 0 END) AS Days31_60,
           SUM(CASE WHEN DATEDIFF(DAY,i.InvoiceDate,GETDATE()) BETWEEN 61 AND 90 THEN (i.GrandTotal-i.PaidAmount) ELSE 0 END) AS Days61_90,
           SUM(CASE WHEN DATEDIFF(DAY,i.InvoiceDate,GETDATE()) > 90 THEN (i.GrandTotal-i.PaidAmount) ELSE 0 END) AS Days90Plus
    FROM dbo.Invoices i
    INNER JOIN dbo.Clients c ON c.ClientID=i.ClientID
    WHERE (@ClinicID IS NULL OR i.ClinicID=@ClinicID) AND i.IsCancelled=0 AND i.PaymentStatus <> 'PAID'
    GROUP BY c.ClientID, c.FirstName, c.LastName;
END
GO