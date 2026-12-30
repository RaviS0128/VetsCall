-- ============================================================================
-- File: 04_Billing_GST_PlanBuilder_Payments.sql
-- Covers: Goods/Services, Formulary ADP, Plans, GST Split Invoices, Payments
-- ============================================================================
USE VetsCallDB;
GO

-- Unified Goods (Pharmacy/Petshop) & Services (Consult/Lab/Surgery/Cage)
CREATE TABLE dbo.GoodsServices (
    ItemID              INT IDENTITY(1,1) PRIMARY KEY,
    ItemCode            NVARCHAR(40)  NOT NULL UNIQUE, -- SKU / Barcode
    ItemName            NVARCHAR(180) NOT NULL,
    NickName            NVARCHAR(80)  NULL,
    ItemType            NVARCHAR(15)  NOT NULL CHECK (ItemType IN ('GOODS','SERVICE','EDUCATION','CONSENT')),
    CategoryName        NVARCHAR(80)  NOT NULL,
    SubCategoryName     NVARCHAR(80)  NULL,
    HsnSacCode          NVARCHAR(20)  NOT NULL, -- HSN for Goods, SAC for Services
    GstRatePct          DECIMAL(5,2)  NOT NULL DEFAULT 0.00, -- 0, 5, 12, 18, 28
    IsPriceInclusiveTax BIT           NOT NULL DEFAULT 1, -- True = MRP reverse tax
    UnitFee             DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    ServiceFee          DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    MinSalePrice        DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    PricingFormulaType  TINYINT       NOT NULL DEFAULT 1, -- 1: Qty*(Unit+Srv), 2: (Qty*Unit)+Srv
    IsDrug              BIT NOT NULL DEFAULT 0,
    IsControlledDrug    BIT NOT NULL DEFAULT 0,
    DrugSchedule        NVARCHAR(20)  NULL, -- H, H1, X
    IsVaccine           BIT NOT NULL DEFAULT 0,
    ReminderDueDays     INT NULL, -- Self-reminding vaccine interval
    IsInventoryTracked  BIT NOT NULL DEFAULT 0,
    IsConsumable        BIT NOT NULL DEFAULT 0,
    IsLabItem           BIT NOT NULL DEFAULT 0,
    IsBoardingCage      BIT NOT NULL DEFAULT 0,
    ThresholdQty        DECIMAL(12,2) NOT NULL DEFAULT 0,
    ReorderQty          DECIMAL(12,2) NOT NULL DEFAULT 0,
    IsActive            BIT NOT NULL DEFAULT 1
);

-- Formulary (Automatic Drug Processing - ADP)
CREATE TABLE dbo.FormularyRules (
    RuleID          INT IDENTITY(1,1) PRIMARY KEY,
    ItemID          INT NOT NULL REFERENCES dbo.GoodsServices(ItemID),
    SpeciesID       INT NOT NULL REFERENCES dbo.MasterSpecies(SpeciesID),
    Route           NVARCHAR(30) NOT NULL, -- ORAL, IV, IM, SC, TOPICAL
    Indication      NVARCHAR(120) NULL,
    DefaultDoseMgKg DECIMAL(10,4) NOT NULL,
    MinDoseMgKg     DECIMAL(10,4) NOT NULL,
    MaxDoseMgKg     DECIMAL(10,4) NOT NULL,
    StrengthMgPerUnit DECIMAL(10,4) NOT NULL, -- e.g. 50mg/mL or 250mg/tab
    DosageForm      NVARCHAR(30) NOT NULL, -- mL, Tablet, Capsule
    FrequencyText   NVARCHAR(80) NOT NULL, -- e.g. 'Twice daily for 5 days'
    Directions      NVARCHAR(300) NULL
);

-- Treatment Plans (Active -> Estimate -> Cart -> Performed)
CREATE TABLE dbo.TreatmentPlans (
    PlanID          BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    MedicalRecordID BIGINT NOT NULL REFERENCES dbo.MedicalRecords(MedicalRecordID),
    PatientID       INT NOT NULL REFERENCES dbo.Patients(PatientID),
    ClientID        INT NOT NULL REFERENCES dbo.Clients(ClientID),
    PlanStatus      NVARCHAR(15) NOT NULL DEFAULT 'ACTIVE'
                    CHECK (PlanStatus IN ('ACTIVE','ESTIMATE','CART','PERFORMED','CANCELLED')),
    PrimaryDoctorID INT NULL REFERENCES dbo.Users(UserID),
    ClientSigPath   NVARCHAR(300) NULL, -- Signed estimate
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.TreatmentPlanItems (
    PlanItemID      BIGINT IDENTITY(1,1) PRIMARY KEY,
    PlanID          BIGINT NOT NULL REFERENCES dbo.TreatmentPlans(PlanID),
    ItemID          INT NOT NULL REFERENCES dbo.GoodsServices(ItemID),
    DoctorID        INT NULL REFERENCES dbo.Users(UserID),
    Quantity        DECIMAL(10,2) NOT NULL DEFAULT 1,
    InvoicedQty     DECIMAL(10,2) NOT NULL DEFAULT 0, -- Supports partial IPD invoicing
    UnitPrice       DECIMAL(12,2) NOT NULL,
    ServiceFee      DECIMAL(12,2) NOT NULL DEFAULT 0,
    DiscountPct     DECIMAL(5,2)  NOT NULL DEFAULT 0,
    BatchID         BIGINT NULL,
    DosageNote      NVARCHAR(300) NULL,
    SortOrder       INT NOT NULL DEFAULT 0,
    IsDeclined      BIT NOT NULL DEFAULT 0
);

-- Financial-Year Sequential GST Invoice Counters (Thread-safe via UPDLOCK)
CREATE TABLE dbo.InvoiceSequences (
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    FinancialYear   CHAR(7) NOT NULL, -- e.g. '2026-27'
    InvoiceCategory CHAR(7) NOT NULL CHECK (InvoiceCategory IN ('SERVICE','GOODS')),
    LastNumber      INT NOT NULL DEFAULT 0,
    PRIMARY KEY (ClinicID, FinancialYear, InvoiceCategory)
);

-- GST Invoices (Split into SERVICE vs GOODS automatically)
CREATE TABLE dbo.Invoices (
    InvoiceID           BIGINT IDENTITY(1,1) PRIMARY KEY,
    InvoiceNumber       NVARCHAR(40)  NOT NULL UNIQUE, -- SRV/2026-27/0001 or GDS/2026-27/0001
    InvoiceCategory     CHAR(7)       NOT NULL CHECK (InvoiceCategory IN ('SERVICE','GOODS')),
    ClinicID            INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ClientID            INT NULL REFERENCES dbo.Clients(ClientID), -- NULL allowed for Walk-in OTC
    PatientID           INT NULL REFERENCES dbo.Patients(PatientID),
    ParentCheckoutGroup UNIQUEIDENTIFIER NOT NULL, -- Links split SRV + GDS invoices together
    InvoiceDate         DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    PlaceOfSupplyState  NVARCHAR(10) NOT NULL,
    IsInterState        BIT NOT NULL DEFAULT 0, -- 0 = CGST+SGST, 1 = IGST
    ClientGSTIN         NVARCHAR(20) NULL,
    TaxableTotal        DECIMAL(12,2) NOT NULL,
    CgstTotal           DECIMAL(12,2) NOT NULL DEFAULT 0,
    SgstTotal           DECIMAL(12,2) NOT NULL DEFAULT 0,
    IgstTotal           DECIMAL(12,2) NOT NULL DEFAULT 0,
    RoundOff            DECIMAL(6,2)  NOT NULL DEFAULT 0,
    GrandTotal          DECIMAL(12,2) NOT NULL,
    PaidAmount          DECIMAL(12,2) NOT NULL DEFAULT 0,
    PaymentStatus       NVARCHAR(15)  NOT NULL DEFAULT 'UNPAID'
                        CHECK (PaymentStatus IN ('UNPAID','PARTIAL','PAID','CANCELLED')),
    PharmacistUserID    INT NULL REFERENCES dbo.Users(UserID),
    CreatedBy           INT NOT NULL REFERENCES dbo.Users(UserID),
    IsCancelled         BIT NOT NULL DEFAULT 0,
    CancelReason        NVARCHAR(250) NULL
);

CREATE TABLE dbo.InvoiceItems (
    InvoiceItemID   BIGINT IDENTITY(1,1) PRIMARY KEY,
    InvoiceID       BIGINT NOT NULL REFERENCES dbo.Invoices(InvoiceID),
    ItemID          INT NOT NULL REFERENCES dbo.GoodsServices(ItemID),
    HsnSacCode      NVARCHAR(20)  NOT NULL,
    Quantity        DECIMAL(10,2) NOT NULL,
    UnitRate        DECIMAL(12,2) NOT NULL,
    DiscountAmount  DECIMAL(12,2) NOT NULL DEFAULT 0,
    TaxableAmount   DECIMAL(12,2) NOT NULL,
    GstRatePct      DECIMAL(5,2)  NOT NULL,
    CgstAmount      DECIMAL(12,2) NOT NULL DEFAULT 0,
    SgstAmount      DECIMAL(12,2) NOT NULL DEFAULT 0,
    IgstAmount      DECIMAL(12,2) NOT NULL DEFAULT 0,
    LineTotal       DECIMAL(12,2) NOT NULL,
    BatchNumber     NVARCHAR(60)  NULL,
    ExpiryDate      DATE NULL,
    DoctorID        INT NULL REFERENCES dbo.Users(UserID)
);

-- Multi-Tender Payments
CREATE TABLE dbo.Payments (
    PaymentID       BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ClientID        INT NULL REFERENCES dbo.Clients(ClientID),
    InvoiceID       BIGINT NULL REFERENCES dbo.Invoices(InvoiceID),
    PaymentMode     NVARCHAR(25) NOT NULL, -- CASH, CARD, UPI, CHEQUE, CREDIT, MEMBERSHIP, COUPON
    Amount          DECIMAL(12,2) NOT NULL,
    ReferenceNo     NVARCHAR(80) NULL,
    PaymentDate     DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    IsDeposited     BIT NOT NULL DEFAULT 0,
    ReceivedBy      INT NOT NULL REFERENCES dbo.Users(UserID)
);

-- Prepaid Membership Cards
CREATE TABLE dbo.MembershipCards (
    CardID          INT IDENTITY(1,1) PRIMARY KEY,
    CardNumber      NVARCHAR(40) NOT NULL UNIQUE,
    ClientID        INT NOT NULL REFERENCES dbo.Clients(ClientID),
    PlanName        NVARCHAR(80) NOT NULL,
    BalanceAmount   DECIMAL(12,2) NOT NULL DEFAULT 0,
    DiscountPct     DECIMAL(5,2)  NOT NULL DEFAULT 0,
    ValidFrom       DATE NOT NULL,
    ValidUntil      DATE NOT NULL,
    IsActive        BIT NOT NULL DEFAULT 1
);
GO