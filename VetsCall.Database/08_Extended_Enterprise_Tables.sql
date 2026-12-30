-- ============================================================================
-- File: 08_Extended_Enterprise_Tables.sql
-- Software: Vets Call Enterprise (MS SQL Server 2019/2022)
-- Adds all 49 remaining tables so 100% of the 22-module blueprint exists.
-- ============================================================================
USE VetsCallDB;
GO

-- 1. Waiting List Logs (Module 5)
CREATE TABLE dbo.WaitingListLogs (
    LogID           BIGINT IDENTITY(1,1) PRIMARY KEY,
    AppointmentID   BIGINT NOT NULL REFERENCES dbo.Appointments(AppointmentID),
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    OldStatus       NVARCHAR(25) NULL,
    NewStatus       NVARCHAR(25) NOT NULL,
    IsCartReady     BIT NOT NULL DEFAULT 0,
    ChangedBy       INT NOT NULL REFERENCES dbo.Users(UserID),
    ChangedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

-- 2. Staff Commissions (Module 6)
CREATE TABLE dbo.StaffCommissions (
    CommissionID    INT IDENTITY(1,1) PRIMARY KEY,
    UserID          INT NOT NULL REFERENCES dbo.Users(UserID),
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    CategoryName    NVARCHAR(80) NOT NULL,
    CommissionPct   DECIMAL(5,2) NOT NULL DEFAULT 0,
    EffectiveFrom   DATE NOT NULL,
    IsActive        BIT NOT NULL DEFAULT 1
);

-- 3–5. Dynamic EMR Form Templates, Responses & Attachments (Module 7)
CREATE TABLE dbo.EmrFormTemplates (
    TemplateID      INT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    TemplateType    NVARCHAR(20) NOT NULL CHECK (TemplateType IN ('HISTORY','EXAM','CONSENT','DISCHARGE')),
    TemplateName    NVARCHAR(150) NOT NULL,
    SpeciesID       INT NULL REFERENCES dbo.MasterSpecies(SpeciesID),
    FormSchemaJson  NVARCHAR(MAX) NOT NULL,
    IsActive        BIT NOT NULL DEFAULT 1,
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.EmrFormResponses (
    ResponseID      BIGINT IDENTITY(1,1) PRIMARY KEY,
    MedicalRecordID BIGINT NOT NULL REFERENCES dbo.MedicalRecords(MedicalRecordID),
    TemplateID      INT NOT NULL REFERENCES dbo.EmrFormTemplates(TemplateID),
    ResponseJson    NVARCHAR(MAX) NOT NULL,
    ClinicianID     INT NOT NULL REFERENCES dbo.Users(UserID),
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.EmrAttachments (
    AttachmentID    BIGINT IDENTITY(1,1) PRIMARY KEY,
    MedicalRecordID BIGINT NOT NULL REFERENCES dbo.MedicalRecords(MedicalRecordID),
    FileCategory    NVARCHAR(30) NOT NULL, -- XRAY, USG, PDF, PHOTO, AUDIO, VIDEO
    FileName        NVARCHAR(200) NOT NULL,
    FilePath        NVARCHAR(400) NOT NULL,
    MimeType        NVARCHAR(100) NULL,
    UploadedBy      INT NOT NULL REFERENCES dbo.Users(UserID),
    UploadedAt      DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

-- 6–7. Clinic-Wise Item Prices & Credit Notes (Module 8)
CREATE TABLE dbo.ClinicItemPrices (
    PriceID         INT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ItemID          INT NOT NULL REFERENCES dbo.GoodsServices(ItemID),
    UnitFee         DECIMAL(12,2) NOT NULL DEFAULT 0,
    ServiceFee      DECIMAL(12,2) NOT NULL DEFAULT 0,
    MrpPrice        DECIMAL(12,2) NOT NULL DEFAULT 0,
    MinSalePrice    DECIMAL(12,2) NOT NULL DEFAULT 0,
    IsActive        BIT NOT NULL DEFAULT 1,
    CONSTRAINT UQ_ClinicItem UNIQUE (ClinicID, ItemID)
);

CREATE TABLE dbo.CreditNotes (
    CreditNoteID    BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ClientID        INT NOT NULL REFERENCES dbo.Clients(ClientID),
    InvoiceID       BIGINT NULL REFERENCES dbo.Invoices(InvoiceID),
    CreditNoteNo    NVARCHAR(40) NOT NULL UNIQUE,
    Amount          DECIMAL(12,2) NOT NULL,
    Reason          NVARCHAR(250) NULL,
    CreatedBy       INT NOT NULL REFERENCES dbo.Users(UserID),
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

-- 8. GST Tax Configurations (Module 9)
CREATE TABLE dbo.TaxConfigurations (
    TaxConfigID     INT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    TaxName         NVARCHAR(60) NOT NULL, -- GST 0%, GST 5%, GST 12%, GST 18%
    ItemType        CHAR(7) NOT NULL CHECK (ItemType IN ('SERVICE','GOODS')),
    TotalRatePct    DECIMAL(5,2) NOT NULL,
    CgstPct         DECIMAL(5,2) NOT NULL,
    SgstPct         DECIMAL(5,2) NOT NULL,
    IgstPct         DECIMAL(5,2) NOT NULL,
    IsTaxInclusive  BIT NOT NULL DEFAULT 1,
    IsDefault       BIT NOT NULL DEFAULT 0
);

-- 9. Drug Generics (Module 10)
CREATE TABLE dbo.DrugGenerics (
    GenericID       INT IDENTITY(1,1) PRIMARY KEY,
    GenericClass    NVARCHAR(100) NOT NULL,
    GenericName     NVARCHAR(150) NOT NULL UNIQUE,
    ScheduleCode    NVARCHAR(20) NULL,
    IsControlled    BIT NOT NULL DEFAULT 0,
    Notes           NVARCHAR(300) NULL
);

-- 10–15. Laboratory Templates, Results, Operative, Anesthesia & External Lab Queue (Module 11)
CREATE TABLE dbo.LabTemplates (
    LabTemplateID   INT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ItemID          INT NULL REFERENCES dbo.GoodsServices(ItemID),
    TemplateName    NVARCHAR(150) NOT NULL,
    FormatType      NVARCHAR(20) NOT NULL DEFAULT 'TABLE', -- TABLE, RICHTEXT
    ColumnCount     TINYINT NOT NULL DEFAULT 4,
    SpeciesID       INT NULL REFERENCES dbo.MasterSpecies(SpeciesID),
    RichTextBody    NVARCHAR(MAX) NULL,
    IsActive        BIT NOT NULL DEFAULT 1
);

CREATE TABLE dbo.LabTemplateFields (
    FieldID         INT IDENTITY(1,1) PRIMARY KEY,
    LabTemplateID   INT NOT NULL REFERENCES dbo.LabTemplates(LabTemplateID),
    ParameterName   NVARCHAR(120) NOT NULL,
    Unit            NVARCHAR(30) NULL,
    RefLow          DECIMAL(12,4) NULL,
    RefHigh         DECIMAL(12,4) NULL,
    RefRangeText    NVARCHAR(120) NULL,
    SortOrder       INT NOT NULL DEFAULT 0
);

CREATE TABLE dbo.LabResults (
    LabResultID     BIGINT IDENTITY(1,1) PRIMARY KEY,
    LabOrderID      BIGINT NOT NULL REFERENCES dbo.LabOrders(LabOrderID),
    ParameterName   NVARCHAR(120) NOT NULL,
    ResultValue     NVARCHAR(120) NOT NULL,
    Unit            NVARCHAR(30) NULL,
    RefRangeText    NVARCHAR(120) NULL,
    Flag            NVARCHAR(10) NULL -- LOW, NORMAL, HIGH, CRITICAL
);

CREATE TABLE dbo.OperativeReports (
    OperativeID     BIGINT IDENTITY(1,1) PRIMARY KEY,
    MedicalRecordID BIGINT NOT NULL REFERENCES dbo.MedicalRecords(MedicalRecordID),
    PatientID       INT NOT NULL REFERENCES dbo.Patients(PatientID),
    PreOpDiagnosis  NVARCHAR(300) NULL,
    PostOpDiagnosis NVARCHAR(300) NULL,
    SurgeonID       INT NOT NULL REFERENCES dbo.Users(UserID),
    AssistantsText  NVARCHAR(250) NULL,
    ProcedureNotes  NVARCHAR(MAX) NULL,
    StartedAt       DATETIME2 NULL,
    EndedAt         DATETIME2 NULL,
    FollowUpDate    DATE NULL,
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.AnesthesiaReports (
    AnesthesiaID    BIGINT IDENTITY(1,1) PRIMARY KEY,
    MedicalRecordID BIGINT NOT NULL REFERENCES dbo.MedicalRecords(MedicalRecordID),
    PatientID       INT NOT NULL REFERENCES dbo.Patients(PatientID),
    ProtocolName    NVARCHAR(150) NOT NULL,
    PreMedDrug      NVARCHAR(200) NULL,
    InductionDrug   NVARCHAR(200) NULL,
    MaintenanceGas  NVARCHAR(100) NULL,
    VitalsLogJson   NVARCHAR(MAX) NULL,
    DoctorID        INT NOT NULL REFERENCES dbo.Users(UserID),
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.ExternalLabQueue (
    QueueID         BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    LabVendor       NVARCHAR(40) NOT NULL, -- IDEXX, ANTECH, HESKA, FUJI
    RequisitionId   NVARCHAR(60) NOT NULL,
    RawFilePath     NVARCHAR(400) NULL,
    PayloadXmlJson  NVARCHAR(MAX) NULL,
    QueueStatus     NVARCHAR(20) NOT NULL DEFAULT 'PENDING', -- PENDING, MATCHED, APPROVED, REJECTED
    ReceivedAt      DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ApprovedBy      INT NULL REFERENCES dbo.Users(UserID)
);

-- 16–19. Staff Messaging, Client Communications & Call Memos (Module 12)
CREATE TABLE dbo.StaffMessages (
    StaffMsgID      BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    SenderID        INT NOT NULL REFERENCES dbo.Users(UserID),
    Subject         NVARCHAR(200) NULL,
    BodyText        NVARCHAR(MAX) NOT NULL,
    Priority        NVARCHAR(20) NOT NULL DEFAULT 'NORMAL', -- NORMAL, URGENT, EXTREME
    IsPublic        BIT NOT NULL DEFAULT 0,
    ActionRequired  BIT NOT NULL DEFAULT 0,
    PatientID       INT NULL REFERENCES dbo.Patients(PatientID),
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.StaffMessageRecipients (
    RecipientRowID  BIGINT IDENTITY(1,1) PRIMARY KEY,
    StaffMsgID      BIGINT NOT NULL REFERENCES dbo.StaffMessages(StaffMsgID),
    RecipientUserID INT NOT NULL REFERENCES dbo.Users(UserID),
    IsRead          BIT NOT NULL DEFAULT 0,
    ReadAt          DATETIME2 NULL,
    ActionNote      NVARCHAR(300) NULL
);

CREATE TABLE dbo.ClientCommunications (
    CommID          BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ClientID        INT NOT NULL REFERENCES dbo.Clients(ClientID),
    PatientID       INT NULL REFERENCES dbo.Patients(PatientID),
    Channel         NVARCHAR(20) NOT NULL, -- EMAIL, SMS, WHATSAPP, PORTAL
    Direction       NVARCHAR(10) NOT NULL, -- OUT, IN
    Subject         NVARCHAR(200) NULL,
    BodyText        NVARCHAR(MAX) NOT NULL,
    SentByUserID    INT NULL REFERENCES dbo.Users(UserID),
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.CallMemos (
    MemoID          BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ClientID        INT NOT NULL REFERENCES dbo.Clients(ClientID),
    PatientID       INT NULL REFERENCES dbo.Patients(PatientID),
    MedicalRecordID BIGINT NULL REFERENCES dbo.MedicalRecords(MedicalRecordID),
    CallerPhone     NVARCHAR(30) NULL,
    MemoText        NVARCHAR(MAX) NOT NULL,
    AssignedUserID  INT NULL REFERENCES dbo.Users(UserID),
    FollowUpDone    BIT NOT NULL DEFAULT 0,
    CreatedBy       INT NOT NULL REFERENCES dbo.Users(UserID),
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

-- 20–21. Vaccine Rules & Compliance Call Logs (Module 14)
CREATE TABLE dbo.VaccineRules (
    RuleID              INT IDENTITY(1,1) PRIMARY KEY,
    ItemID              INT NOT NULL REFERENCES dbo.GoodsServices(ItemID),
    SpeciesID           INT NULL REFERENCES dbo.MasterSpecies(SpeciesID),
    BoosterItemID       INT NULL REFERENCES dbo.GoodsServices(ItemID),
    DueAfterDays        INT NOT NULL DEFAULT 365,
    SelfReminding       BIT NOT NULL DEFAULT 1,
    NotifyBeforeDays    INT NOT NULL DEFAULT 7,
    IsActive            BIT NOT NULL DEFAULT 1
);

CREATE TABLE dbo.ComplianceCallLogs (
    CallLogID       BIGINT IDENTITY(1,1) PRIMARY KEY,
    ReminderID      BIGINT NOT NULL REFERENCES dbo.PatientReminders(ReminderID),
    ClientID        INT NOT NULL REFERENCES dbo.Clients(ClientID),
    Outcome         NVARCHAR(40) NOT NULL, -- BOOKED, NO_ANSWER, CALLBACK, DECLINED
    Remarks         NVARCHAR(400) NULL,
    CalledBy        INT NOT NULL REFERENCES dbo.Users(UserID),
    CalledAt        DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

-- 22–24. Email Templates, SMS Templates & Outgoing Message Log (Module 15)
CREATE TABLE dbo.EmailTemplates (
    TemplateID      INT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    TemplateKey     NVARCHAR(60) NOT NULL,
    Subject         NVARCHAR(250) NOT NULL,
    BodyHtml        NVARCHAR(MAX) NOT NULL,
    IncludeUnsub    BIT NOT NULL DEFAULT 1,
    IsActive        BIT NOT NULL DEFAULT 1
);

CREATE TABLE dbo.SmsTemplates (
    TemplateID      INT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    TemplateKey     NVARCHAR(60) NOT NULL,
    BodyText        NVARCHAR(500) NOT NULL,
    DltTemplateId   NVARCHAR(60) NULL,
    IsActive        BIT NOT NULL DEFAULT 1
);

CREATE TABLE dbo.OutgoingMessageLog (
    LogID           BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    Channel         NVARCHAR(15) NOT NULL, -- EMAIL, SMS, WHATSAPP
    Recipient       NVARCHAR(180) NOT NULL,
    Subject         NVARCHAR(250) NULL,
    BodyText        NVARCHAR(MAX) NOT NULL,
    Status          NVARCHAR(20) NOT NULL DEFAULT 'QUEUED', -- QUEUED, SENT, FAILED
    ErrorMessage    NVARCHAR(400) NULL,
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    SentAt          DATETIME2 NULL
);

-- 25–29. Financials: BankDeposits, CashHandovers, ClientLedger, DebitNotes, Statements (Module 16)
CREATE TABLE dbo.BankDeposits (
    DepositID       BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    DepositDate     DATE NOT NULL,
    PaymentMode     NVARCHAR(30) NOT NULL,
    Amount          DECIMAL(12,2) NOT NULL,
    BankRefNo       NVARCHAR(80) NULL,
    DepositedBy     INT NOT NULL REFERENCES dbo.Users(UserID),
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.CashHandovers (
    HandoverID      BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ShiftDate       DATE NOT NULL,
    OpeningCash     DECIMAL(12,2) NOT NULL DEFAULT 0,
    ClosingCash     DECIMAL(12,2) NOT NULL DEFAULT 0,
    Variance        DECIMAL(12,2) NOT NULL DEFAULT 0,
    FromUserID      INT NOT NULL REFERENCES dbo.Users(UserID),
    ToUserID        INT NULL REFERENCES dbo.Users(UserID),
    Notes           NVARCHAR(300) NULL,
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.ClientLedger (
    LedgerID        BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ClientID        INT NOT NULL REFERENCES dbo.Clients(ClientID),
    EntryType       NVARCHAR(25) NOT NULL, -- INVOICE, PAYMENT, CREDIT, DEBIT, INTEREST, REFUND
    RefDocNo        NVARCHAR(60) NULL,
    DebitAmount     DECIMAL(12,2) NOT NULL DEFAULT 0,
    CreditAmount    DECIMAL(12,2) NOT NULL DEFAULT 0,
    RunningBalance  DECIMAL(12,2) NOT NULL DEFAULT 0,
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.DebitNotes (
    DebitNoteID     BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ClientID        INT NULL REFERENCES dbo.Clients(ClientID),
    VendorID        INT NULL REFERENCES dbo.Vendors(VendorID),
    DebitNoteNo     NVARCHAR(40) NOT NULL UNIQUE,
    Amount          DECIMAL(12,2) NOT NULL,
    Reason          NVARCHAR(250) NOT NULL,
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.GeneratedStatements (
    StatementID     BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ClientID        INT NOT NULL REFERENCES dbo.Clients(ClientID),
    PeriodFrom      DATE NOT NULL,
    PeriodTo        DATE NOT NULL,
    ClosingBalance  DECIMAL(12,2) NOT NULL,
    InterestCharged DECIMAL(12,2) NOT NULL DEFAULT 0,
    PdfPath         NVARCHAR(400) NULL,
    SentEmailAt     DATETIME2 NULL,
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

-- 30–35. Inventory: VendorItems, PurchaseOrderItems, GoodsReceiptNotes, GrnItems, BinLocations, ShrinkLogs (Module 17)
CREATE TABLE dbo.VendorItems (
    VendorItemID    INT IDENTITY(1,1) PRIMARY KEY,
    VendorID        INT NOT NULL REFERENCES dbo.Vendors(VendorID),
    ItemID          INT NOT NULL REFERENCES dbo.GoodsServices(ItemID),
    VendorSku       NVARCHAR(60) NULL,
    PackType        NVARCHAR(40) NULL,
    QtyPerPack      DECIMAL(10,2) NOT NULL DEFAULT 1,
    UnitCost        DECIMAL(12,2) NOT NULL DEFAULT 0,
    MinOrderQty     DECIMAL(10,2) NOT NULL DEFAULT 1,
    IsPreferred     BIT NOT NULL DEFAULT 0
);

CREATE TABLE dbo.PurchaseOrderItems (
    PoItemID        BIGINT IDENTITY(1,1) PRIMARY KEY,
    PoID            BIGINT NOT NULL REFERENCES dbo.PurchaseOrders(PoID),
    ItemID          INT NOT NULL REFERENCES dbo.GoodsServices(ItemID),
    OrderedQty      DECIMAL(12,2) NOT NULL,
    ReceivedQty     DECIMAL(12,2) NOT NULL DEFAULT 0,
    UnitCost        DECIMAL(12,2) NOT NULL,
    TaxPct          DECIMAL(5,2) NOT NULL DEFAULT 0,
    LineTotal       DECIMAL(12,2) NOT NULL
);

CREATE TABLE dbo.GoodsReceiptNotes (
    GrnID           BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    GrnNumber       NVARCHAR(40) NOT NULL UNIQUE,
    PoID            BIGINT NULL REFERENCES dbo.PurchaseOrders(PoID),
    VendorID        INT NOT NULL REFERENCES dbo.Vendors(VendorID),
    VendorInvoiceNo NVARCHAR(60) NULL,
    ReceivedDate    DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    ReceivedBy      INT NOT NULL REFERENCES dbo.Users(UserID)
);

CREATE TABLE dbo.GrnItems (
    GrnItemID       BIGINT IDENTITY(1,1) PRIMARY KEY,
    GrnID           BIGINT NOT NULL REFERENCES dbo.GoodsReceiptNotes(GrnID),
    ItemID          INT NOT NULL REFERENCES dbo.GoodsServices(ItemID),
    BatchNumber     NVARCHAR(60) NOT NULL,
    ExpiryDate      DATE NOT NULL,
    ReceivedQty     DECIMAL(12,2) NOT NULL,
    FreeQty         DECIMAL(12,2) NOT NULL DEFAULT 0,
    UnitCost        DECIMAL(12,2) NOT NULL,
    MrpPrice        DECIMAL(12,2) NOT NULL DEFAULT 0
);

CREATE TABLE dbo.BinLocations (
    BinID           INT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    BinCode         NVARCHAR(40) NOT NULL,
    Description     NVARCHAR(150) NULL,
    CONSTRAINT UQ_ClinicBin UNIQUE (ClinicID, BinCode)
);

CREATE TABLE dbo.ShrinkLogs (
    ShrinkID        BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ItemID          INT NOT NULL REFERENCES dbo.GoodsServices(ItemID),
    BatchID         BIGINT NULL REFERENCES dbo.StockBatches(BatchID),
    ShrinkQty       DECIMAL(12,2) NOT NULL,
    UnitCost        DECIMAL(12,2) NOT NULL,
    Reason          NVARCHAR(60) NOT NULL, -- EXPIRED, DAMAGED, LOST, CONSUMED
    Remarks         NVARCHAR(300) NULL,
    CreatedBy       INT NOT NULL REFERENCES dbo.Users(UserID),
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

-- 36–38. Central Warehouse: TransitPartners, WarehouseDispatches, TransferRequests (Module 18)
CREATE TABLE dbo.TransitPartners (
    PartnerID       INT IDENTITY(1,1) PRIMARY KEY,
    PartnerName     NVARCHAR(120) NOT NULL,
    ContactPhone    NVARCHAR(30) NULL,
    TrackingUrlTpl  NVARCHAR(300) NULL,
    IsActive        BIT NOT NULL DEFAULT 1
);

CREATE TABLE dbo.WarehouseDispatches (
    DispatchID      BIGINT IDENTITY(1,1) PRIMARY KEY,
    WarehouseID     INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ToClinicID      INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    PoID            BIGINT NULL REFERENCES dbo.PurchaseOrders(PoID),
    PartnerID       INT NULL REFERENCES dbo.TransitPartners(PartnerID),
    CourierAwB      NVARCHAR(80) NULL,
    Status          NVARCHAR(20) NOT NULL DEFAULT 'DISPATCHED', -- PREPARED, DISPATCHED, RECEIVED
    DispatchedBy    INT NOT NULL REFERENCES dbo.Users(UserID),
    DispatchedAt    DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.TransferRequests (
    TrID            BIGINT IDENTITY(1,1) PRIMARY KEY,
    FromClinicID    INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ToClinicID      INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ItemID          INT NOT NULL REFERENCES dbo.GoodsServices(ItemID),
    RequestedQty    DECIMAL(12,2) NOT NULL,
    AcceptedQty     DECIMAL(12,2) NOT NULL DEFAULT 0,
    Status          NVARCHAR(20) NOT NULL DEFAULT 'PENDING', -- PENDING, ACCEPTED, REJECTED
    RequestedBy     INT NOT NULL REFERENCES dbo.Users(UserID),
    RequestedAt     DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

-- 39–42. Admissions Hierarchy: Buildings, Floors, CageTypes, InpatientFlowSheets (Module 19)
CREATE TABLE dbo.Buildings (
    BuildingID      INT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    BuildingName    NVARCHAR(100) NOT NULL
);

CREATE TABLE dbo.Floors (
    FloorID         INT IDENTITY(1,1) PRIMARY KEY,
    BuildingID      INT NOT NULL REFERENCES dbo.Buildings(BuildingID),
    FloorName       NVARCHAR(60) NOT NULL
);

CREATE TABLE dbo.CageTypes (
    CageTypeID      INT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ItemID          INT NULL REFERENCES dbo.GoodsServices(ItemID),
    TypeName        NVARCHAR(80) NOT NULL, -- Large Dog Cage, Cat Suite, Isolation
    DailyRate       DECIMAL(10,2) NOT NULL DEFAULT 0,
    SecondaryRate   DECIMAL(10,2) NOT NULL DEFAULT 0,
    MaxOccupancy    INT NOT NULL DEFAULT 1
);

CREATE TABLE dbo.InpatientFlowSheets (
    FlowSheetID     BIGINT IDENTITY(1,1) PRIMARY KEY,
    AdmissionID     BIGINT NOT NULL REFERENCES dbo.Admissions(AdmissionID),
    FlowDate        DATE NOT NULL,
    IntervalMins    INT NOT NULL DEFAULT 30,
    ShiftNotes      NVARCHAR(500) NULL,
    CreatedBy       INT NOT NULL REFERENCES dbo.Users(UserID),
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

-- 43–44. Membership Plans & Transactions (Module 20)
CREATE TABLE dbo.MembershipPlans (
    PlanID          INT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    PlanName        NVARCHAR(100) NOT NULL, -- Gold, Silver, Platinum, Annual Wellness
    ValidityDays    INT NOT NULL DEFAULT 365,
    Price           DECIMAL(12,2) NOT NULL DEFAULT 0,
    DefaultDiscPct  DECIMAL(5,2) NOT NULL DEFAULT 10,
    IsActive        BIT NOT NULL DEFAULT 1
);

CREATE TABLE dbo.MembershipCardTransactions (
    CardTxnID       BIGINT IDENTITY(1,1) PRIMARY KEY,
    CardID          INT NOT NULL REFERENCES dbo.MembershipCards(CardID),
    TxnType         NVARCHAR(20) NOT NULL, -- TOPUP, REDEEM, REFUND
    Amount          DECIMAL(12,2) NOT NULL,
    InvoiceID       BIGINT NULL REFERENCES dbo.Invoices(InvoiceID),
    Remarks         NVARCHAR(250) NULL,
    CreatedBy       INT NOT NULL REFERENCES dbo.Users(UserID),
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

-- 45–47. Client Portal Requests, Demographic Changes & Auto-Login Tokens (Module 21)
CREATE TABLE dbo.PortalRequests (
    RequestID       BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ClientID        INT NOT NULL REFERENCES dbo.Clients(ClientID),
    PatientID       INT NULL REFERENCES dbo.Patients(PatientID),
    RequestType     NVARCHAR(25) NOT NULL, -- APPOINTMENT, REFILL, CANCEL
    PreferredDate   DATETIME2 NULL,
    Details         NVARCHAR(500) NULL,
    Status          NVARCHAR(20) NOT NULL DEFAULT 'PENDING',
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.DemographicChangeQueue (
    ChangeID        BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClientID        INT NOT NULL REFERENCES dbo.Clients(ClientID),
    FieldJson       NVARCHAR(MAX) NOT NULL,
    Status          NVARCHAR(20) NOT NULL DEFAULT 'PENDING',
    ReviewedBy      INT NULL REFERENCES dbo.Users(UserID),
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.PortalAutoLoginTokens (
    TokenID         BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClientID        INT NOT NULL REFERENCES dbo.Clients(ClientID),
    TokenHash       NVARCHAR(128) NOT NULL UNIQUE,
    RedirectPath    NVARCHAR(200) NOT NULL DEFAULT '~/Portal/BookAppointment.aspx',
    ExpiresAt       DATETIME2 NOT NULL,
    UsedAt          DATETIME2 NULL
);

-- 48–49. BI Report Catalog & Resource Library (Module 22)
CREATE TABLE dbo.ReportCatalog (
    ReportID        INT IDENTITY(1,1) PRIMARY KEY,
    Category        NVARCHAR(60) NOT NULL, -- FINANCIAL, COMPLIANCE, AUDIT, INVENTORY, IPD
    ReportName      NVARCHAR(150) NOT NULL,
    ProcedureName   NVARCHAR(120) NOT NULL,
    RdlcPath        NVARCHAR(250) NULL,
    RequiredPerm    NVARCHAR(80) NOT NULL DEFAULT 'REPORTS.VIEW',
    IsActive        BIT NOT NULL DEFAULT 1
);

CREATE TABLE dbo.ResourceLibrary (
    ResourceID      INT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ResourceType    NVARCHAR(30) NOT NULL, -- SOP, EDUCATION, CONSENT, FORM
    Title           NVARCHAR(200) NOT NULL,
    FilePath        NVARCHAR(400) NULL,
    BodyText        NVARCHAR(MAX) NULL,
    IsInternalOnly  BIT NOT NULL DEFAULT 1,
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
GO