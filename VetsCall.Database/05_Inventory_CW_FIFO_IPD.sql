-- ============================================================================
-- File: 05_Inventory_CW_FIFO_IPD.sql
-- Covers: FIFO Batches, PO/GRN, CW Transfers, Labs, IPD Cages & Flow Sheets
-- ============================================================================
USE VetsCallDB;
GO

CREATE TABLE dbo.Vendors (
    VendorID            INT IDENTITY(1,1) PRIMARY KEY,
    VendorName          NVARCHAR(150) NOT NULL,
    IsCentralWarehouse  BIT NOT NULL DEFAULT 0, -- Maps internal CW as a special vendor
    GSTIN               NVARCHAR(20)  NULL,
    DrugLicenseNo       NVARCHAR(50)  NULL,
    CurrencyCode        CHAR(3) NOT NULL DEFAULT 'INR',
    PaymentTerms        NVARCHAR(60)  NULL,
    Phone               NVARCHAR(30)  NULL,
    Email               NVARCHAR(150) NULL,
    IsActive            BIT NOT NULL DEFAULT 1
);

-- Lot / Batch-wise Inventory (Powers exact FIFO & FEFO dispensing)
CREATE TABLE dbo.StockBatches (
    BatchID         BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ItemID          INT NOT NULL REFERENCES dbo.GoodsServices(ItemID),
    Manufacturer    NVARCHAR(120) NULL,
    BatchNumber     NVARCHAR(60)  NOT NULL,
    ExpiryDate      DATE NOT NULL,
    BinLocation     NVARCHAR(40)  NULL,
    PurchaseCost    DECIMAL(12,2) NOT NULL,
    MrpPrice        DECIMAL(12,2) NOT NULL,
    QtyReceived     DECIMAL(12,2) NOT NULL,
    QtyOnHand       DECIMAL(12,2) NOT NULL,
    ReceivedDate    DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
CREATE INDEX IX_StockBatches_FIFO ON dbo.StockBatches(ClinicID, ItemID, QtyOnHand, ExpiryDate, ReceivedDate);

-- Append-Only Stock Audit Ledger
CREATE TABLE dbo.StockTransactions (
    TxnID           BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ItemID          INT NOT NULL REFERENCES dbo.GoodsServices(ItemID),
    BatchID         BIGINT NOT NULL REFERENCES dbo.StockBatches(BatchID),
    TxnType         NVARCHAR(20) NOT NULL CHECK (TxnType IN ('GRN','SALE','RETURN','SHRINK','TO_OUT','TO_IN','CW_DISPATCH')),
    QtyDelta        DECIMAL(12,2) NOT NULL, -- +ve in, -ve out
    UnitCost        DECIMAL(12,2) NOT NULL,
    ReferenceDoc    NVARCHAR(60)  NULL,
    CreatedBy       INT NOT NULL REFERENCES dbo.Users(UserID),
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

-- Purchase Orders (to External Vendors OR Central Warehouse)
CREATE TABLE dbo.PurchaseOrders (
    PoID            BIGINT IDENTITY(1,1) PRIMARY KEY,
    PoNumber        NVARCHAR(40) NOT NULL UNIQUE,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    VendorID        INT NOT NULL REFERENCES dbo.Vendors(VendorID),
    PoStatus        NVARCHAR(20) NOT NULL DEFAULT 'PENDING_APPROVAL'
                    CHECK (PoStatus IN ('DRAFT','PENDING_APPROVAL','APPROVED','PARTIAL','CLOSED','CANCELLED')),
    TotalAmount     DECIMAL(12,2) NOT NULL DEFAULT 0,
    OrderDate       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ApprovedBy      INT NULL REFERENCES dbo.Users(UserID)
);

-- Clinic-to-Clinic Transfer Requests & Orders
CREATE TABLE dbo.TransferOrders (
    TransferOrderID     BIGINT IDENTITY(1,1) PRIMARY KEY,
    ToNumber            NVARCHAR(40) NOT NULL UNIQUE,
    FromClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ToClinicID          INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    TransitPartner      NVARCHAR(100) NULL,
    CourierTrackingNo   NVARCHAR(80)  NULL,
    Status              NVARCHAR(20) NOT NULL DEFAULT 'DISPATCHED'
                        CHECK (Status IN ('REQUESTED','APPROVED','DISPATCHED','RECEIVED','CANCELLED')),
    CreatedAt           DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

-- Lab Orders (Unique Requisition ID links Analyzer Uploader files!)
CREATE TABLE dbo.LabOrders (
    LabOrderID      BIGINT IDENTITY(1,1) PRIMARY KEY,
    RequisitionID   NVARCHAR(40) NOT NULL UNIQUE, -- e.g. 'REQ-20261220-0042'
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    PatientID       INT NOT NULL REFERENCES dbo.Patients(PatientID),
    MedicalRecordID BIGINT NOT NULL REFERENCES dbo.MedicalRecords(MedicalRecordID),
    ItemID          INT NOT NULL REFERENCES dbo.GoodsServices(ItemID),
    OrderedByID     INT NOT NULL REFERENCES dbo.Users(UserID),
    EnteredByID     INT NULL REFERENCES dbo.Users(UserID),
    ApprovedByID    INT NULL REFERENCES dbo.Users(UserID), -- Senior Vet approval
    ResultJson      NVARCHAR(MAX) NULL,
    AttachmentPath  NVARCHAR(300) NULL,
    Status          NVARCHAR(20) NOT NULL DEFAULT 'PENDING'
                    CHECK (Status IN ('PENDING','ENTERED','APPROVED','POSTED')),
    ResultDate      DATETIME2 NULL,
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

-- IPD / Admission Hierarchy: Buildings -> Wards -> Cages -> Admissions -> Flow Sheets
CREATE TABLE dbo.Wards (
    WardID      INT IDENTITY(1,1) PRIMARY KEY,
    ClinicID    INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    BuildingName NVARCHAR(80) NOT NULL,
    FloorName   NVARCHAR(40)  NOT NULL,
    WardName    NVARCHAR(80)  NOT NULL -- ICU, Isolation, Cat Suite, Boarding
);

CREATE TABLE dbo.Cages (
    CageID          INT IDENTITY(1,1) PRIMARY KEY,
    WardID          INT NOT NULL REFERENCES dbo.Wards(WardID),
    CageNumber      NVARCHAR(30) NOT NULL,
    CageItemID      INT NOT NULL REFERENCES dbo.GoodsServices(ItemID), -- Daily pricing item
    MaxOccupancy    INT NOT NULL DEFAULT 1,
    Status          NVARCHAR(20) NOT NULL DEFAULT 'FREE'
                    CHECK (Status IN ('FREE','RESERVED','OCCUPIED','CLEANING'))
);

CREATE TABLE dbo.Admissions (
    AdmissionID         BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID            INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    PatientID           INT NOT NULL REFERENCES dbo.Patients(PatientID),
    CageID              INT NOT NULL REFERENCES dbo.Cages(CageID),
    AdmissionType       NVARCHAR(15) NOT NULL CHECK (AdmissionType IN ('CLINICAL','BOARDING')),
    ClinicalCondition   NVARCHAR(40) NULL, -- Stable, Critical, Infectious
    AdmittedAt          DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ExpectedDischarge   DATE NOT NULL,
    ActualDischargeAt   DATETIME2 NULL,
    AdvancePaid         DECIMAL(12,2) NOT NULL DEFAULT 0,
    DischargeStatus     NVARCHAR(30) NULL -- Recovered, Referred, Deceased, Euthanized
);

-- Hourly Electronic Inpatient Flow Sheet (Yellow = Due -> Green = Done & Auto-Cart)
CREATE TABLE dbo.InpatientFlowEntries (
    FlowEntryID     BIGINT IDENTITY(1,1) PRIMARY KEY,
    AdmissionID     BIGINT NOT NULL REFERENCES dbo.Admissions(AdmissionID),
    FlowDate        DATE NOT NULL,
    ScheduledHour   TINYINT NOT NULL CHECK (ScheduledHour BETWEEN 0 AND 23),
    FlowGroup       NVARCHAR(30) NOT NULL, -- NURSING, VITALS, OBSERVATION, RX_MEDICINE
    TaskLabel       NVARCHAR(150) NOT NULL,
    PlanItemID      BIGINT NULL REFERENCES dbo.TreatmentPlanItems(PlanItemID),
    CellStatus      NVARCHAR(15) NOT NULL DEFAULT 'DUE' CHECK (CellStatus IN ('DUE','DONE','SKIPPED')),
    RecordedValue   NVARCHAR(200) NULL,
    RecordedBy      INT NULL REFERENCES dbo.Users(UserID),
    RecordedAt      DATETIME2 NULL
);
CREATE INDEX IX_FlowEntries_Board ON dbo.InpatientFlowEntries(AdmissionID, FlowDate, CellStatus);
GO