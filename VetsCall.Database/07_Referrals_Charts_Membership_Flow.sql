-- ============================================================================
-- File: 07_Referrals_Charts_Membership_Flow.sql
-- Software: Vets Call (ASP.NET WebForms + C# + MS SQL Server)
-- Covers exact fields from UI Presentation PDF (Pages 6–35)
-- ============================================================================
USE VetsCallDB;
GO

-- Alter Clients table to match exact UI Registration fields (Presentation p.7)
ALTER TABLE dbo.Clients ADD
    FullNameOtherLang       NVARCHAR(160) NULL,
    AdditionalPhones        NVARCHAR(150) NULL, -- Comma-separated phones
    FaxNo                   NVARCHAR(30)  NULL,
    AddressLine2            NVARCHAR(250) NULL,
    GuardianEmail           NVARCHAR(150) NULL,
    GuardianPhone           NVARCHAR(30)  NULL,
    Occupation              NVARCHAR(100) NULL,
    ClientDeclinesEmail     BIT NOT NULL DEFAULT 0,
    GenerateInternalEmail   BIT NOT NULL DEFAULT 0,
    ReferringClinicID       INT NULL,
    ReferringDoctorID       INT NULL,
    DoNotContactReferral    BIT NOT NULL DEFAULT 0;
GO

-- Alter Patients table to match exact UI Registration fields (Presentation p.8)
ALTER TABLE dbo.Patients ADD
    PatientNameOtherLang    NVARCHAR(120) NULL,
    AgeYears                INT NULL,
    AgeMonths               INT NULL,
    AgeWeeks                INT NULL,
    WeightUnit              CHAR(2) NOT NULL DEFAULT 'KG' CHECK (WeightUnit IN ('KG','G','LB','OZ')),
    PatientStatus           NVARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    ReferringDoctorID       INT NULL,
    DoNotContactReferral    BIT NOT NULL DEFAULT 0;
GO

-- 1. Referral Clinics & Doctors (Presentation p.31–34)
CREATE TABLE dbo.ReferralClinics (
    ReferralClinicID    INT IDENTITY(1,1) PRIMARY KEY,
    ClinicName          NVARCHAR(160) NOT NULL,
    AddressLine1        NVARCHAR(250) NULL,
    City                NVARCHAR(100) NULL,
    StateName           NVARCHAR(100) NULL,
    ZipCode             NVARCHAR(20)  NULL,
    Phone               NVARCHAR(30)  NULL,
    Email               NVARCHAR(150) NULL,
    ClinicNotes         NVARCHAR(500) NULL,
    IsActive            BIT NOT NULL DEFAULT 1,
    CreatedAt           DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.ReferralDoctors (
    ReferralDoctorID    INT IDENTITY(1,1) PRIMARY KEY,
    ReferralClinicID    INT NOT NULL REFERENCES dbo.ReferralClinics(ReferralClinicID),
    DoctorName          NVARCHAR(140) NOT NULL,
    StaffCategory       NVARCHAR(60)  NOT NULL DEFAULT 'Veterinary Doctor',
    Email               NVARCHAR(150) NULL,
    Phone               NVARCHAR(30)  NULL,
    StaffNotes          NVARCHAR(500) NULL,
    IsActive            BIT NOT NULL DEFAULT 1
);

-- 2. Clinical Exam Visual Charts: Eye / Body / Dental (Presentation p.20–22)
CREATE TABLE dbo.ExamChartAnnotations (
    AnnotationID        BIGINT IDENTITY(1,1) PRIMARY KEY,
    MedicalRecordID     BIGINT NOT NULL REFERENCES dbo.MedicalRecords(MedicalRecordID),
    PatientID           INT NOT NULL REFERENCES dbo.Patients(PatientID),
    ChartType           NVARCHAR(15) NOT NULL CHECK (ChartType IN ('EYE','BODY','DENTAL')),
    CanvasPngPath       NVARCHAR(300) NOT NULL, -- Saved from HTML5 canvas base64 PNG
    AnnotationNotes     NVARCHAR(MAX) NULL,
    ClinicianID         INT NOT NULL REFERENCES dbo.Users(UserID),
    CreatedAt           DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

-- 3. Client Credits Breakdown Ledger (Presentation p.10)
CREATE TABLE dbo.ClientCreditAccounts (
    CreditEntryID       BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClientID            INT NOT NULL REFERENCES dbo.Clients(ClientID),
    ClinicID            INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    CreditCategory      NVARCHAR(30) NOT NULL
                        CHECK (CreditCategory IN ('ADVANCE_PAYMENT','EXCESS_PAYMENT','ADJUSTMENT','BAD_DEBT','MANUAL_DISCOUNT','COUPON','RETURN_GOODS')),
    AmountDelta         DECIMAL(12,2) NOT NULL, -- +ve credit added, -ve credit applied
    InvoiceID           BIGINT NULL REFERENCES dbo.Invoices(InvoiceID),
    Remarks             NVARCHAR(300) NULL,
    CreatedBy           INT NOT NULL REFERENCES dbo.Users(UserID),
    CreatedAt           DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

-- 4. Membership Coupons & Loyalty Points (Presentation p.35)
CREATE TABLE dbo.MembershipCoupons (
    CouponID            INT IDENTITY(1,1) PRIMARY KEY,
    CardID              INT NULL REFERENCES dbo.MembershipCards(CardID),
    ClientID            INT NOT NULL REFERENCES dbo.Clients(ClientID),
    CouponCode          NVARCHAR(40) NOT NULL UNIQUE,
    CouponTitle         NVARCHAR(100) NOT NULL, -- e.g. 'Gold Card Coupon', 'Silver Card Coupon'
    FaceValue           DECIMAL(10,2) NOT NULL,
    BalanceValue        DECIMAL(10,2) NOT NULL,
    ExpiryDate          DATE NULL,
    IsActive            BIT NOT NULL DEFAULT 1
);

CREATE TABLE dbo.LoyaltyPointsLedger (
    LoyaltyTxnID        BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClientID            INT NOT NULL REFERENCES dbo.Clients(ClientID),
    InvoiceID           BIGINT NULL REFERENCES dbo.Invoices(InvoiceID),
    PointsDelta         INT NOT NULL,
    Description         NVARCHAR(200) NULL,
    CreatedAt           DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

-- 5. Message Board & Client Portal Messages (Presentation p.6)
CREATE TABLE dbo.MessageBoardEntries (
    MessageID           BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID            INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    Scope               NVARCHAR(15) NOT NULL CHECK (Scope IN ('PRIVATE','PUBLIC','PORTAL')),
    ClientID            INT NULL REFERENCES dbo.Clients(ClientID),
    PatientID           INT NULL REFERENCES dbo.Patients(PatientID),
    SenderName          NVARCHAR(120) NOT NULL,
    RecipientScope      NVARCHAR(120) NOT NULL DEFAULT 'All',
    BodyText            NVARCHAR(MAX) NOT NULL,
    IsHidden            BIT NOT NULL DEFAULT 0,
    ActionRequired      BIT NOT NULL DEFAULT 0,
    IsActionDone        BIT NOT NULL DEFAULT 0,
    CreatedAt           DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
CREATE INDEX IX_MessageBoard_Feed ON dbo.MessageBoardEntries(ClinicID, Scope, IsHidden, CreatedAt DESC);

-- 6. 30-Minute Slot Precision for IPD In-Patient Form (Presentation p.30)
ALTER TABLE dbo.InpatientFlowEntries ADD
    ScheduledMinute     TINYINT NOT NULL DEFAULT 0 CHECK (ScheduledMinute IN (0, 30));
GO