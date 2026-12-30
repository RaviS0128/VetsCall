-- >>> 01_Master_Config_RBAC.sql

-- ============================================================================
-- Vets Call Enterprise Practice Management (MS SQL Server 2019/2022)
-- File: 01_Master_Config_RBAC.sql
-- Covers: Multi-Clinic Groups, Users, Multi-Role RBAC (700+ Menus), Config
-- ============================================================================

CREATE DATABASE VetsCallDB;
GO
USE VetsCallDB;
GO

-- 1. Clinic Group (Parent entity for multi-location hospital chains)
CREATE TABLE dbo.ClinicGroups (
    ClinicGroupID     INT IDENTITY(1,1) PRIMARY KEY,
    GroupName         NVARCHAR(150) NOT NULL,
    LogoPath          NVARCHAR(300) NULL,
    AddressLine1      NVARCHAR(200) NULL,
    City              NVARCHAR(100) NULL,
    StateCode         NVARCHAR(10)  NULL, -- GST State Code e.g. '27' Maharashtra
    CountryCode       CHAR(2)       NOT NULL DEFAULT 'IN',
    Phone             NVARCHAR(30)  NULL,
    Email             NVARCHAR(150) NULL,
    Website           NVARCHAR(200) NULL,
    IsActive          BIT           NOT NULL DEFAULT 1,
    CreatedAt         DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME()
);

-- 2. Clinics (Also represents Central Warehouse via IsCentralWarehouse = 1)
CREATE TABLE dbo.Clinics (
    ClinicID              INT IDENTITY(1,1) PRIMARY KEY,
    ClinicGroupID         INT NOT NULL REFERENCES dbo.ClinicGroups(ClinicGroupID),
    ClinicCode            NVARCHAR(20)  NOT NULL UNIQUE,
    ClinicName            NVARCHAR(150) NOT NULL,
    IsCentralWarehouse    BIT           NOT NULL DEFAULT 0,
    IsMobileClinic        BIT           NOT NULL DEFAULT 0,
    AddressLine1          NVARCHAR(250) NULL,
    City                  NVARCHAR(100) NULL,
    StateName             NVARCHAR(100) NULL,
    StateCode             NVARCHAR(10)  NOT NULL DEFAULT '27', -- Crucial for CGST/SGST vs IGST
    ZipCode               NVARCHAR(20)  NULL,
    Phone                 NVARCHAR(30)  NULL,
    Email                 NVARCHAR(150) NULL,
    CurrencyCode          CHAR(3)       NOT NULL DEFAULT 'INR',
    GSTIN                 NVARCHAR(20)  NULL,
    DrugLicenseNo         NVARCHAR(50)  NULL,
    WeightUnit            NVARCHAR(10)  NOT NULL DEFAULT 'kg',
    TempUnit              CHAR(1)       NOT NULL DEFAULT 'C',
    EmrLockHours          INT           NOT NULL DEFAULT 72,
    ServiceInvoicePrefix  NVARCHAR(20)  NOT NULL DEFAULT 'SRV',
    GoodsInvoicePrefix    NVARCHAR(20)  NOT NULL DEFAULT 'GDS',
    PoPrefix              NVARCHAR(20)  NOT NULL DEFAULT 'PO',
    GrnPrefix             NVARCHAR(20)  NOT NULL DEFAULT 'GRN',
    ToPrefix              NVARCHAR(20)  NOT NULL DEFAULT 'TO',
    OpenTime              TIME(0)       NOT NULL DEFAULT '09:00',
    CloseTime             TIME(0)       NOT NULL DEFAULT '21:00',
    MinApptIntervalMins   INT           NOT NULL DEFAULT 15,
    LogoPath              NVARCHAR(300) NULL,
    IsActive              BIT           NOT NULL DEFAULT 1,
    CreatedAt             DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME()
);

-- 3. Roles (Predefined + Custom)
CREATE TABLE dbo.Roles (
    RoleID          INT IDENTITY(1,1) PRIMARY KEY,
    RoleName        NVARCHAR(80)  NOT NULL UNIQUE, -- SuperUser, Owner, Doctor, Receptionist, Tech, Pharmacist, Client
    IsSystemRole    BIT           NOT NULL DEFAULT 0,
    IsStaffRole     BIT           NOT NULL DEFAULT 1,
    Description     NVARCHAR(250) NULL
);

-- 4. Application Menus & Granular Links (Supports 700+ permissions)
CREATE TABLE dbo.AppMenus (
    MenuID          INT IDENTITY(1,1) PRIMARY KEY,
    ParentMenuID    INT NULL REFERENCES dbo.AppMenus(MenuID),
    PermissionKey   NVARCHAR(100) NOT NULL UNIQUE, -- e.g. 'EMR.SOAP.EDIT', 'BILLING.GST.VOID'
    DisplayName     NVARCHAR(120) NOT NULL,
    PageUrl         NVARCHAR(250) NULL,
    MenuGroup       NVARCHAR(60)  NOT NULL,
    SortOrder       INT           NOT NULL DEFAULT 0,
    IsVisibleInNav  BIT           NOT NULL DEFAULT 1
);

CREATE TABLE dbo.RolePermissions (
    RoleID      INT NOT NULL REFERENCES dbo.Roles(RoleID),
    MenuID      INT NOT NULL REFERENCES dbo.AppMenus(MenuID),
    CanView     BIT NOT NULL DEFAULT 0,
    CanAdd      BIT NOT NULL DEFAULT 0,
    CanEdit     BIT NOT NULL DEFAULT 0,
    CanDelete   BIT NOT NULL DEFAULT 0,
    CanApprove  BIT NOT NULL DEFAULT 0,
    PRIMARY KEY (RoleID, MenuID)
);

-- 5. Users (Supports multiple login IDs for same physical staff member)
CREATE TABLE dbo.Users (
    UserID              INT IDENTITY(1,1) PRIMARY KEY,
    StaffGroupKey       UNIQUEIDENTIFIER NULL, -- Links multiple logins of same person
    Username            NVARCHAR(80)  NOT NULL UNIQUE,
    PasswordHash        NVARCHAR(256) NOT NULL, -- PBKDF2 hash
    PasswordSalt        NVARCHAR(128) NOT NULL,
    FullName            NVARCHAR(150) NOT NULL,
    Designation         NVARCHAR(100) NULL,
    Qualification       NVARCHAR(150) NULL,
    LicenseNumber       NVARCHAR(80)  NULL, -- Vet Council / Pharmacist Reg No
    Email               NVARCHAR(150) NOT NULL,
    Phone               NVARCHAR(30)  NULL,
    RoleID              INT NOT NULL REFERENCES dbo.Roles(RoleID),
    DefaultClinicID     INT NULL REFERENCES dbo.Clinics(ClinicID),
    ClientID            INT NULL, -- Populated when Role = Client Portal user
    SignatureImagePath  NVARCHAR(300) NULL,
    ServicePremiumPct   DECIMAL(5,2)  NOT NULL DEFAULT 0.00, -- Senior Doctor markup %
    LandingPageUrl      NVARCHAR(250) NULL,
    IsDoctor            BIT NOT NULL DEFAULT 0,
    IsPharmacist        BIT NOT NULL DEFAULT 0,
    IsActive            BIT NOT NULL DEFAULT 1,
    LastLoginAt         DATETIME2 NULL,
    CreatedAt           DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

-- 6. Staff-to-Clinic Assignment (Multi-location restriction)
CREATE TABLE dbo.UserClinicAccess (
    UserID      INT NOT NULL REFERENCES dbo.Users(UserID),
    ClinicID    INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    PRIMARY KEY (UserID, ClinicID)
);

-- 7. 100+ Configurable Parameters (Key-Value per Clinic)
CREATE TABLE dbo.ClinicParameters (
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ParamKey        NVARCHAR(100) NOT NULL, -- e.g. 'GST.AUTO_SPLIT_ENABLED', 'EMR.LOCK_HOURS'
    ParamValue      NVARCHAR(500) NOT NULL,
    ParamGroup      NVARCHAR(50)  NOT NULL, -- General, Inventory, EmailSMS, Portal, Financial, SOAP
    Description     NVARCHAR(250) NULL,
    UpdatedBy       INT NULL REFERENCES dbo.Users(UserID),
    UpdatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    PRIMARY KEY (ClinicID, ParamKey)
);

-- 8. Email & SMS Templates ($$tag$$ merge placeholders)
CREATE TABLE dbo.MessageTemplates (
    TemplateID      INT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NULL REFERENCES dbo.Clinics(ClinicID),
    Channel         NVARCHAR(10)  NOT NULL CHECK (Channel IN ('EMAIL','SMS','WHATSAPP','CERT')),
    TemplateCode    NVARCHAR(60)  NOT NULL, -- WELCOME, VACCINE_REMINDER, APPT_CONFIRM, RABIES_CERT
    Subject         NVARCHAR(250) NULL,
    BodyHtml        NVARCHAR(MAX) NOT NULL,
    IsActive        BIT           NOT NULL DEFAULT 1
);

-- 9. Audit Log (Immutable security & accounting trail)
CREATE TABLE dbo.AuditLogs (
    AuditLogID      BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NULL,
    UserID          INT NULL,
    ModuleName      NVARCHAR(60)  NOT NULL,
    ActionType      NVARCHAR(40)  NOT NULL, -- CREATE, UPDATE, CANCEL, LOCK, LOGIN, TRANSFER
    EntityName      NVARCHAR(80)  NOT NULL,
    EntityID        NVARCHAR(60)  NOT NULL,
    OldValueJson    NVARCHAR(MAX) NULL,
    NewValueJson    NVARCHAR(MAX) NULL,
    IpAddress       NVARCHAR(50)  NULL,
    CreatedAt       DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME()
);
CREATE INDEX IX_AuditLogs_Entity ON dbo.AuditLogs(EntityName, EntityID, CreatedAt DESC);
GO

-- Seed Baseline Roles
INSERT INTO dbo.Roles (RoleName, IsSystemRole, IsStaffRole, Description) VALUES
('SuperUser',       1, 1, 'Full unrestricted access across all clinics and 100+ parameters'),
('ClinicOwner',     1, 1, 'Financial, BI reports, staff setup and clinic operations'),
('Doctor',          1, 1, 'Clinical EMR, SOAP, Plan Builder, Labs, Prescriptions'),
('Receptionist',    1, 1, 'Registration, Appointments, Waiting List, Payments'),
('Technician',      1, 1, 'Vitals, Lab entry, IPD flow sheets'),
('Pharmacist',      1, 1, 'OTC POS, Controlled Drugs, Inventory GRN & Expiry'),
('Client',          1, 0, 'Pet owner portal user');
GO


-- >>> 02_Client_Patient_EMR_SOAP.sql

-- ============================================================================
-- File: 02_Client_Patient_EMR_SOAP.sql
-- Covers: Masters, Clients, Patients, POMR, SOAP, Vitals, Consent, Vaccines
-- ============================================================================
USE VetsCallDB;
GO

-- Patient Masters (Species -> Breed -> Color linked dropdowns)
CREATE TABLE dbo.MasterSpecies (
    SpeciesID       INT IDENTITY(1,1) PRIMARY KEY,
    SpeciesName     NVARCHAR(60) NOT NULL UNIQUE, -- Canine, Feline, Equine, Avian, Exotic
    IsActive        BIT NOT NULL DEFAULT 1
);

CREATE TABLE dbo.MasterBreeds (
    BreedID         INT IDENTITY(1,1) PRIMARY KEY,
    SpeciesID       INT NOT NULL REFERENCES dbo.MasterSpecies(SpeciesID),
    BreedName       NVARCHAR(100) NOT NULL,
    ImagePath       NVARCHAR(300) NULL
);

CREATE TABLE dbo.MasterColors (
    ColorID         INT IDENTITY(1,1) PRIMARY KEY,
    SpeciesID       INT NULL REFERENCES dbo.MasterSpecies(SpeciesID),
    ColorName       NVARCHAR(60) NOT NULL,
    SwatchHex       CHAR(7) NULL
);

-- Clients (Pet Owners / Breeders)
CREATE TABLE dbo.Clients (
    ClientID            INT IDENTITY(1,1) PRIMARY KEY,
    HomeClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ClientCode          NVARCHAR(25)  NOT NULL UNIQUE,
    Title               NVARCHAR(15)  NULL, -- Mr, Mrs, Dr
    FirstName           NVARCHAR(80)  NOT NULL,
    LastName            NVARCHAR(80)  NULL,
    GuardianName        NVARCHAR(120) NULL,
    PhonePrimary        NVARCHAR(25)  NOT NULL,
    PhoneSecondary      NVARCHAR(25)  NULL,
    Email               NVARCHAR(150) NULL,
    AddressLine1        NVARCHAR(250) NULL,
    City                NVARCHAR(100) NULL,
    StateCode           NVARCHAR(10)  NOT NULL DEFAULT '27',
    ZipCode             NVARCHAR(20)  NULL,
    Nationality         NVARCHAR(60)  NULL,
    ClientGSTIN         NVARCHAR(20)  NULL, -- Printed on GST invoices
    ReferralSource      NVARCHAR(100) NULL, -- How did you hear about us
    PreferredDoctorID   INT NULL REFERENCES dbo.Users(UserID),
    ClientAlert         NVARCHAR(500) NULL,
    CurrentBalance      DECIMAL(12,2) NOT NULL DEFAULT 0.00, -- +ve = Due (Debit), -ve = Advance (Credit)
    NpsScore            INT NULL CHECK (NpsScore BETWEEN 0 AND 10),
    IsActive            BIT NOT NULL DEFAULT 1,
    CreatedAt           DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
CREATE INDEX IX_Clients_Search ON dbo.Clients(PhonePrimary, FirstName, LastName, Email);

-- Patients (Supports Equine multi-ownership via separate link table)
CREATE TABLE dbo.Patients (
    PatientID           INT IDENTITY(1,1) PRIMARY KEY,
    ClientID            INT NOT NULL REFERENCES dbo.Clients(ClientID),
    HomeClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    PatientCode         NVARCHAR(25)  NOT NULL UNIQUE,
    PatientName         NVARCHAR(100) NOT NULL,
    SpeciesID           INT NOT NULL REFERENCES dbo.MasterSpecies(SpeciesID),
    BreedID             INT NULL REFERENCES dbo.MasterBreeds(BreedID),
    ColorID             INT NULL REFERENCES dbo.MasterColors(ColorID),
    Gender              NVARCHAR(20)  NOT NULL, -- Male, Female, Neutered Male, Spayed Female
    DateOfBirth         DATE NULL,
    CurrentWeightKg     DECIMAL(8,3)  NULL,
    BloodType           NVARCHAR(20)  NULL,
    MicrochipID         NVARCHAR(50)  NULL,
    RabiesTagNo         NVARCHAR(50)  NULL,
    LocalLicenseNo      NVARCHAR(60)  NULL,
    IdentificationMark  NVARCHAR(200) NULL,
    PetMood             NVARCHAR(40)  NULL, -- Calm, Aggressive, Anxious
    PatientAlert        NVARCHAR(500) NULL,
    PhotoPath           NVARCHAR(300) NULL,
    IsDeceased          BIT NOT NULL DEFAULT 0,
    IsActive            BIT NOT NULL DEFAULT 1,
    CreatedAt           DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
CREATE INDEX IX_Patients_Client ON dbo.Patients(ClientID, PatientName);

-- Multiple Legacy Case Numbers (Paper-to-Paperless migration)
CREATE TABLE dbo.PatientCaseNumbers (
    CaseNumberID    INT IDENTITY(1,1) PRIMARY KEY,
    PatientID       INT NOT NULL REFERENCES dbo.Patients(PatientID),
    CaseNumber      NVARCHAR(50) NOT NULL,
    SourceNote      NVARCHAR(120) NULL
);

-- Equine Multi-Ownership & Transfer Audit
CREATE TABLE dbo.PatientOwnershipLog (
    OwnershipLogID  INT IDENTITY(1,1) PRIMARY KEY,
    PatientID       INT NOT NULL REFERENCES dbo.Patients(PatientID),
    FromClientID    INT NULL REFERENCES dbo.Clients(ClientID),
    ToClientID      INT NOT NULL REFERENCES dbo.Clients(ClientID),
    OwnershipPct    DECIMAL(5,2) NOT NULL DEFAULT 100.00,
    TransferredBy   INT NOT NULL REFERENCES dbo.Users(UserID),
    TransferredAt   DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

-- POMR Medical Record Folders (Each ailment = separate folder)
CREATE TABLE dbo.MedicalRecords (
    MedicalRecordID BIGINT IDENTITY(1,1) PRIMARY KEY,
    PatientID       INT NOT NULL REFERENCES dbo.Patients(PatientID),
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    RecordName      NVARCHAR(200) NOT NULL, -- Default: 'Common Patient Medical Record'
    CaseStatus      NVARCHAR(15)  NOT NULL DEFAULT 'ACTIVE' CHECK (CaseStatus IN ('ACTIVE','CLOSED')),
    IsDefaultRecord BIT NOT NULL DEFAULT 0,
    CreatedBy       INT NOT NULL REFERENCES dbo.Users(UserID),
    CreatedAt       DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

-- SOAP Entries (with Author vs Clinician + 72h Medico-Legal Lock)
CREATE TABLE dbo.SoapEntries (
    SoapEntryID         BIGINT IDENTITY(1,1) PRIMARY KEY,
    MedicalRecordID     BIGINT NOT NULL REFERENCES dbo.MedicalRecords(MedicalRecordID),
    PatientID           INT NOT NULL REFERENCES dbo.Patients(PatientID),
    ClinicID            INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    VisitDate           DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    EntryType           NVARCHAR(20) NOT NULL CHECK (EntryType IN ('COMPLAINT','HISTORY','EXAM','ASSESSMENT','NOTE','MEMO','DISCHARGE')),
    Icd10Code           NVARCHAR(20) NULL,
    ContentText         NVARCHAR(MAX) NOT NULL,
    ShowOnClientPortal  BIT NOT NULL DEFAULT 0,
    ClinicianID         INT NOT NULL REFERENCES dbo.Users(UserID), -- Doctor responsible
    AuthorID            INT NOT NULL REFERENCES dbo.Users(UserID), -- Staff who typed it
    IsLocked            BIT NOT NULL DEFAULT 0,
    LockAfterAt         DATETIME2 NOT NULL, -- CreatedAt + Clinic.EmrLockHours (default 72h)
    CreatedAt           DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    UpdatedAt           DATETIME2 NULL
);
CREATE INDEX IX_SoapEntries_Record ON dbo.SoapEntries(MedicalRecordID, VisitDate DESC);

-- Vitals Time-Series (Powers Weight & Temp Trend Graphs)
CREATE TABLE dbo.PatientVitals (
    VitalID             BIGINT IDENTITY(1,1) PRIMARY KEY,
    PatientID           INT NOT NULL REFERENCES dbo.Patients(PatientID),
    MedicalRecordID     BIGINT NULL REFERENCES dbo.MedicalRecords(MedicalRecordID),
    RecordedAt          DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    WeightKg            DECIMAL(8,3) NULL,
    TemperatureC        DECIMAL(5,2) NULL,
    HeartRateBpm        INT NULL,
    RespiratoryRate     INT NULL,
    BloodPressure       NVARCHAR(20) NULL,
    PainScore           INT NULL CHECK (PainScore BETWEEN 0 AND 10),
    MucousMembrane      NVARCHAR(40) NULL,
    CapillaryRefillSec  DECIMAL(4,2) NULL,
    HydrationStatus     NVARCHAR(40) NULL,
    RecordedBy          INT NOT NULL REFERENCES dbo.Users(UserID)
);

-- Digital Consent Forms (Multi-signature PNG storage)
CREATE TABLE dbo.ConsentForms (
    ConsentID           BIGINT IDENTITY(1,1) PRIMARY KEY,
    MedicalRecordID     BIGINT NOT NULL REFERENCES dbo.MedicalRecords(MedicalRecordID),
    PatientID           INT NOT NULL REFERENCES dbo.Patients(PatientID),
    TemplateTitle       NVARCHAR(150) NOT NULL,
    FilledHtml          NVARCHAR(MAX) NOT NULL,
    ClientSignaturePath NVARCHAR(300) NOT NULL,
    WitnessSigPath      NVARCHAR(300) NULL,
    SignedAt            DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

-- Vaccine Reminder Rules & Patient Reminders (Self-reminding + Booster chains)
CREATE TABLE dbo.PatientReminders (
    ReminderID          BIGINT IDENTITY(1,1) PRIMARY KEY,
    PatientID           INT NOT NULL REFERENCES dbo.Patients(PatientID),
    ClinicID            INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ItemID              INT NULL, -- FK to GoodsServices vaccine item
    ReminderTitle       NVARCHAR(150) NOT NULL,
    LastGivenDate       DATE NULL,
    DueDate             DATE NOT NULL,
    ExpiryDate          DATE NULL,
    Status              NVARCHAR(15) NOT NULL DEFAULT 'DUE' CHECK (Status IN ('DUE','OVERDUE','COMPLETED','EXPIRED','DELETED')),
    CallFollowUpNotes   NVARCHAR(500) NULL,
    AssignedProviderID  INT NULL REFERENCES dbo.Users(UserID),
    CreatedAt           DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
CREATE INDEX IX_Reminders_Due ON dbo.PatientReminders(ClinicID, Status, DueDate);

-- Issued Certificates (Rabies, Health, Neutered, Boarding/Travel, Microchip)
CREATE TABLE dbo.IssuedCertificates (
    CertificateID   BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID        INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    PatientID       INT NOT NULL REFERENCES dbo.Patients(PatientID),
    CertType        NVARCHAR(40) NOT NULL, -- VACCINE, RABIES, HEALTH, NEUTERED, TRAVEL, MICROCHIP, EUTHANASIA
    CertNumber      NVARCHAR(40) NOT NULL UNIQUE,
    SignedByVetID   INT NOT NULL REFERENCES dbo.Users(UserID),
    ValidUntil      DATE NULL,
    SnapshotJson    NVARCHAR(MAX) NOT NULL,
    IssuedAt        DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
GO


-- >>> 03_Appointments_Rota_WaitingList.sql

-- ============================================================================
-- File: 03_Appointments_Rota_WaitingList.sql
-- Covers: Schedules, Rota, Rooms, Equipment, Appointments & Waiting List TV
-- ============================================================================
USE VetsCallDB;
GO

CREATE TABLE dbo.AppointmentTypes (
    ApptTypeID          INT IDENTITY(1,1) PRIMARY KEY,
    ClinicID            INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    TypeName            NVARCHAR(80) NOT NULL, -- Outpatient, Surgery, Video Consult, Grooming
    ColorHex            CHAR(7)      NOT NULL DEFAULT '#5B21B6',
    DefaultDurationMins INT          NOT NULL DEFAULT 20,
    OnlineAdvanceAmount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    ShowOnClientPortal  BIT          NOT NULL DEFAULT 1,
    EmailNoteTemplate   NVARCHAR(500) NULL
);

CREATE TABLE dbo.ClinicSpaces (
    SpaceID     INT IDENTITY(1,1) PRIMARY KEY,
    ClinicID    INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    SpaceName   NVARCHAR(80) NOT NULL, -- Exam Room 1, Operation Theatre A
    SpaceType   NVARCHAR(40) NOT NULL
);

CREATE TABLE dbo.ClinicEquipment (
    EquipmentID   INT IDENTITY(1,1) PRIMARY KEY,
    ClinicID      INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    EquipmentName NVARCHAR(100) NOT NULL -- Digital X-Ray, Ultrasound, Endoscope
);

-- Normal Weekly Schedule & Split Shifts
CREATE TABLE dbo.DoctorSchedules (
    ScheduleID  INT IDENTITY(1,1) PRIMARY KEY,
    ClinicID    INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    DoctorID    INT NOT NULL REFERENCES dbo.Users(UserID),
    DayOfWeek   TINYINT NOT NULL CHECK (DayOfWeek BETWEEN 0 AND 6), -- 0=Sunday
    StartTime   TIME(0) NOT NULL,
    EndTime     TIME(0) NOT NULL,
    IsActive    BIT NOT NULL DEFAULT 1
);

-- Rota Staff Schedule (Date-specific shifts, night shift, leave)
CREATE TABLE dbo.StaffRota (
    RotaID      INT IDENTITY(1,1) PRIMARY KEY,
    ClinicID    INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    StaffID     INT NOT NULL REFERENCES dbo.Users(UserID),
    ShiftDate   DATE NOT NULL,
    ShiftLabel  NVARCHAR(40) NOT NULL, -- Morning, Evening, Night, Leave, Off
    StartTime   TIME(0) NULL,
    EndTime     TIME(0) NULL,
    ColorHex    CHAR(7) NULL
);

CREATE TABLE dbo.Appointments (
    AppointmentID       BIGINT IDENTITY(1,1) PRIMARY KEY,
    ClinicID            INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
    ClientID            INT NOT NULL REFERENCES dbo.Clients(ClientID),
    PatientID           INT NOT NULL REFERENCES dbo.Patients(PatientID),
    PrimaryDoctorID     INT NULL REFERENCES dbo.Users(UserID),
    ApptTypeID          INT NOT NULL REFERENCES dbo.AppointmentTypes(ApptTypeID),
    SpaceID             INT NULL REFERENCES dbo.ClinicSpaces(SpaceID),
    EquipmentID         INT NULL REFERENCES dbo.ClinicEquipment(EquipmentID),
    StartDateTime       DATETIME2 NOT NULL,
    EndDateTime         DATETIME2 NOT NULL,
    ReasonForVisit      NVARCHAR(300) NULL,
    Status              NVARCHAR(20) NOT NULL DEFAULT 'BOOKED'
                        CHECK (Status IN ('PORTAL_REQ','BOOKED','CHECKIN','WAITING','ATTENDING','COMPLETED','HOSPITALIZED','CANCELLED','NOSHOW')),
    IsCartReadyForPay   BIT NOT NULL DEFAULT 0, -- Drives Red -> Green Cart Icon on Waiting List
    IsHighlightBlink    BIT NOT NULL DEFAULT 0, -- TV Waiting Room Blink highlight
    IsVideoConsult      BIT NOT NULL DEFAULT 0,
    ZoomJoinUrl         NVARCHAR(400) NULL,
    CheckInTime         DATETIME2 NULL,
    AttendingStartTime  DATETIME2 NULL,
    CompletedTime       DATETIME2 NULL,
    BookedViaPortal     BIT NOT NULL DEFAULT 0,
    Notes               NVARCHAR(500) NULL,
    CreatedAt           DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
CREATE INDEX IX_Appts_ClinicDate ON dbo.Appointments(ClinicID, StartDateTime, Status);
GO


-- >>> 04_Billing_GST_PlanBuilder_Payments.sql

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


-- >>> 05_Inventory_CW_FIFO_IPD.sql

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


-- >>> 06_StoredProcedures_GST_FIFO.sql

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


-- >>> 07_Referrals_Charts_Membership_Flow.sql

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


-- >>> 08_Extended_Enterprise_Tables.sql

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


-- >>> 09_All_Stored_Procedures.sql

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


-- >>> 10_Seed_Demo_Users_And_Permissions.sql

-- ============================================================================
-- Vets Call Enterprise Practice Management (MS SQL Server 2019/2022)
-- File: 10_Seed_Demo_Users_And_Permissions.sql
-- Purpose: Ready-to-use dummy Login IDs, Passwords (PBKDF2-HMAC-SHA256,
--          100,000 iterations, matching VetsCall.BAL.SecurityHelper),
--          Clinics, all 67 AppMenus PermissionKeys & RolePermissions.
-- Safe to run multiple times (idempotent IF NOT EXISTS checks).
--
-- DEMO LOGIN CREDENTIALS:
--   Username     | Password    | Role          | Access
--   -------------|-------------|---------------|-------------------------------
--   admin        | Admin@123   | SuperUser     | Full access (all clinics)
--   owner        | Owner@123   | ClinicOwner   | Full access (all clinics)
--   doctor       | Doctor@123  | Doctor        | Clinical, EMR, Labs, IPD, Billing
--   reception    | Recep@123   | Receptionist  | Reg, Appts, Queue, Payments
--   pharmacist   | Pharma@123  | Pharmacist    | OTC POS, Stock, PO, GRN, Drugs
--   tech         | Tech@123    | Technician    | Labs, Vitals, IPD Flow Sheets
--   client       | Client@123  | Client        | Pet Owner Portal (/Portal/MyPets.aspx)
-- ============================================================================
USE VetsCallDB;
GO

-- 1. Ensure Baseline Roles Exist
IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName = 'SuperUser')
    INSERT INTO dbo.Roles (RoleName, IsSystemRole, IsStaffRole, Description)
    VALUES ('SuperUser', 1, 1, 'Full unrestricted access across all clinics and 100+ parameters');
IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName = 'ClinicOwner')
    INSERT INTO dbo.Roles (RoleName, IsSystemRole, IsStaffRole, Description)
    VALUES ('ClinicOwner', 1, 1, 'Financial, BI reports, staff setup and clinic operations');
IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName = 'Doctor')
    INSERT INTO dbo.Roles (RoleName, IsSystemRole, IsStaffRole, Description)
    VALUES ('Doctor', 1, 1, 'Clinical EMR, SOAP, Plan Builder, Labs, Prescriptions');
IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName = 'Receptionist')
    INSERT INTO dbo.Roles (RoleName, IsSystemRole, IsStaffRole, Description)
    VALUES ('Receptionist', 1, 1, 'Registration, Appointments, Waiting List, Payments');
IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName = 'Technician')
    INSERT INTO dbo.Roles (RoleName, IsSystemRole, IsStaffRole, Description)
    VALUES ('Technician', 1, 1, 'Vitals, Lab entry, IPD flow sheets');
IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName = 'Pharmacist')
    INSERT INTO dbo.Roles (RoleName, IsSystemRole, IsStaffRole, Description)
    VALUES ('Pharmacist', 1, 1, 'OTC POS, Controlled Drugs, Inventory GRN & Expiry');
IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName = 'Client')
    INSERT INTO dbo.Roles (RoleName, IsSystemRole, IsStaffRole, Description)
    VALUES ('Client', 1, 0, 'Pet owner portal user');
GO

-- 2. Seed Clinic Group & 3 Clinics (2 Branches + 1 Central Warehouse)
IF NOT EXISTS (SELECT 1 FROM dbo.ClinicGroups WHERE GroupName = 'Vets Call Hospital Group')
    INSERT INTO dbo.ClinicGroups (GroupName, AddressLine1, City, StateCode, CountryCode, Phone, Email, IsActive)
    VALUES ('Vets Call Hospital Group', '101 Bandra Kurla Complex', 'Mumbai', '27', 'IN', '9820000001', 'info@vetscall.in', 1);

DECLARE @GroupID INT = (SELECT TOP 1 ClinicGroupID FROM dbo.ClinicGroups WHERE GroupName = 'Vets Call Hospital Group');

IF NOT EXISTS (SELECT 1 FROM dbo.Clinics WHERE ClinicCode = 'VC-MUM')
    INSERT INTO dbo.Clinics (ClinicGroupID, ClinicCode, ClinicName, IsCentralWarehouse, AddressLine1, City, StateName, StateCode, ZipCode, Phone, Email, CurrencyCode, GSTIN, DrugLicenseNo)
    VALUES (@GroupID, 'VC-MUM', 'Vets Call Main - Mumbai', 0, '101 Bandra Kurla Complex', 'Mumbai', 'Maharashtra', '27', '400051', '9820000001', 'mumbai@vetscall.in', 'INR', '27AABCV1234F1Z5', 'MH-MZ2-104821');

IF NOT EXISTS (SELECT 1 FROM dbo.Clinics WHERE ClinicCode = 'VC-AND')
    INSERT INTO dbo.Clinics (ClinicGroupID, ClinicCode, ClinicName, IsCentralWarehouse, AddressLine1, City, StateName, StateCode, ZipCode, Phone, Email, CurrencyCode, GSTIN, DrugLicenseNo)
    VALUES (@GroupID, 'VC-AND', 'Vets Call Andheri West', 0, '24 Lokhandwala Complex', 'Mumbai', 'Maharashtra', '27', '400053', '9820000002', 'andheri@vetscall.in', 'INR', '27AABCV1234F1Z5', 'MH-MZ2-104822');

IF NOT EXISTS (SELECT 1 FROM dbo.Clinics WHERE ClinicCode = 'VC-CW')
    INSERT INTO dbo.Clinics (ClinicGroupID, ClinicCode, ClinicName, IsCentralWarehouse, AddressLine1, City, StateName, StateCode, ZipCode, Phone, Email, CurrencyCode, GSTIN, DrugLicenseNo)
    VALUES (@GroupID, 'VC-CW', 'Vets Call Central Warehouse', 1, 'Plot 18 MIDC Andheri East', 'Mumbai', 'Maharashtra', '27', '400093', '9820000003', 'warehouse@vetscall.in', 'INR', '27AABCV1234F1Z5', 'MH-MZ2-104899');
GO

-- 3. Seed Patient Masters & 1 Demo Client + Patient (for Portal Login testing)
IF NOT EXISTS (SELECT 1 FROM dbo.MasterSpecies WHERE SpeciesName = 'Canine')
    INSERT INTO dbo.MasterSpecies (SpeciesName, IsActive) VALUES ('Canine', 1), ('Feline', 1), ('Equine', 1), ('Avian', 1), ('Exotic', 1);

DECLARE @CanineID INT = (SELECT TOP 1 SpeciesID FROM dbo.MasterSpecies WHERE SpeciesName = 'Canine');
DECLARE @FelineID INT = (SELECT TOP 1 SpeciesID FROM dbo.MasterSpecies WHERE SpeciesName = 'Feline');

IF NOT EXISTS (SELECT 1 FROM dbo.MasterBreeds WHERE BreedName = 'Labrador Retriever')
    INSERT INTO dbo.MasterBreeds (SpeciesID, BreedName)
    VALUES (@CanineID, 'Labrador Retriever'), (@CanineID, 'German Shepherd'), (@CanineID, 'Shih Tzu'), (@FelineID, 'Persian');

IF NOT EXISTS (SELECT 1 FROM dbo.MasterColors WHERE ColorName = 'Golden')
    INSERT INTO dbo.MasterColors (SpeciesID, ColorName, SwatchHex)
    VALUES (@CanineID, 'Golden', '#D4A017'), (@CanineID, 'Black', '#1F2937'), (@CanineID, 'White', '#F9FAFB'), (@FelineID, 'Brown', '#78350F');

DECLARE @MainClinicID INT = (SELECT TOP 1 ClinicID FROM dbo.Clinics WHERE ClinicCode = 'VC-MUM');

IF NOT EXISTS (SELECT 1 FROM dbo.Clients WHERE ClientCode = 'CL-DEMO-001')
    INSERT INTO dbo.Clients (HomeClinicID, ClientCode, Title, FirstName, LastName, PhonePrimary, Email, AddressLine1, City, StateCode, ZipCode, CurrentBalance, IsActive)
    VALUES (@MainClinicID, 'CL-DEMO-001', 'Mr', 'Rahul', 'Sharma', '9876543210', 'rahul.sharma@example.com', '12 Pali Hill', 'Mumbai', '27', '400050', 0.00, 1);

DECLARE @DemoClientID INT = (SELECT TOP 1 ClientID FROM dbo.Clients WHERE ClientCode = 'CL-DEMO-001');
DECLARE @LabID INT = (SELECT TOP 1 BreedID FROM dbo.MasterBreeds WHERE BreedName = 'Labrador Retriever');
DECLARE @GoldID INT = (SELECT TOP 1 ColorID FROM dbo.MasterColors WHERE ColorName = 'Golden');

IF NOT EXISTS (SELECT 1 FROM dbo.Patients WHERE PatientCode = 'PT-DEMO-001')
    INSERT INTO dbo.Patients (ClientID, HomeClinicID, PatientCode, PatientName, SpeciesID, BreedID, ColorID, Gender, CurrentWeightKg, IsActive)
    VALUES (@DemoClientID, @MainClinicID, 'PT-DEMO-001', 'Bruno', @CanineID, @LabID, @GoldID, 'Male', 24.500, 1);
GO

-- 4. Seed All 7 Demo Login Users (PBKDF2-HMAC-SHA256, 100k iterations)
DECLARE @MainClinicID INT = (SELECT TOP 1 ClinicID FROM dbo.Clinics WHERE ClinicCode = 'VC-MUM');
DECLARE @DemoClientID INT = (SELECT TOP 1 ClientID FROM dbo.Clients WHERE ClientCode = 'CL-DEMO-001');

DECLARE @RoleSuper INT     = (SELECT RoleID FROM dbo.Roles WHERE RoleName = 'SuperUser');
DECLARE @RoleOwner INT     = (SELECT RoleID FROM dbo.Roles WHERE RoleName = 'ClinicOwner');
DECLARE @RoleDoctor INT    = (SELECT RoleID FROM dbo.Roles WHERE RoleName = 'Doctor');
DECLARE @RoleRecep INT     = (SELECT RoleID FROM dbo.Roles WHERE RoleName = 'Receptionist');
DECLARE @RolePharma INT    = (SELECT RoleID FROM dbo.Roles WHERE RoleName = 'Pharmacist');
DECLARE @RoleTech INT      = (SELECT RoleID FROM dbo.Roles WHERE RoleName = 'Technician');
DECLARE @RoleClient INT    = (SELECT RoleID FROM dbo.Roles WHERE RoleName = 'Client');

-- admin / Admin@123
IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Username = 'admin')
    INSERT INTO dbo.Users (Username, PasswordHash, PasswordSalt, FullName, Designation, Email, Phone, RoleID, DefaultClinicID, IsDoctor, IsPharmacist, IsActive)
    VALUES ('admin', '5f7Laq6Zslv13mqTtuprzGU7NcpKX9qgDRlpcqG02PA=', 'EkRyLm7edfQlCfzb+NiblA==', 'System Administrator', 'Super Admin', 'admin@vetscall.in', '9820000010', @RoleSuper, @MainClinicID, 0, 0, 1);

-- owner / Owner@123
IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Username = 'owner')
    INSERT INTO dbo.Users (Username, PasswordHash, PasswordSalt, FullName, Designation, Email, Phone, RoleID, DefaultClinicID, IsDoctor, IsPharmacist, IsActive)
    VALUES ('owner', 'x2pCsDojBWpUrGGRj0MQ7DP6vt+l5NSrcBRohc+egwY=', 'f/PYylgdDPOs9t2CAhTfVw==', 'Dr. Arjun Mehta', 'Clinic Owner', 'owner@vetscall.in', '9820000011', @RoleOwner, @MainClinicID, 1, 0, 1);

-- doctor / Doctor@123
IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Username = 'doctor')
    INSERT INTO dbo.Users (Username, PasswordHash, PasswordSalt, FullName, Designation, Qualification, LicenseNumber, Email, Phone, RoleID, DefaultClinicID, IsDoctor, IsPharmacist, IsActive)
    VALUES ('doctor', 'nC0xs3S6+6ckcLK7qzIzfRoWZMwOllgQE54Kj1tHK2g=', '/L0VQBgbQlKh4FkmP/jO6A==', 'Dr. Priya Nair', 'Senior Veterinarian', 'BVSc & AH, MVSc', 'MSVC-2019-4421', 'doctor@vetscall.in', '9820000012', @RoleDoctor, @MainClinicID, 1, 0, 1);

-- reception / Recep@123
IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Username = 'reception')
    INSERT INTO dbo.Users (Username, PasswordHash, PasswordSalt, FullName, Designation, Email, Phone, RoleID, DefaultClinicID, IsDoctor, IsPharmacist, IsActive)
    VALUES ('reception', 'p4os40JvRk3x8PdbI3zbs8Q1XPlR/A1Xhj9DFNsnowQ=', '5BIZhk1M+uDLWHAefnALtA==', 'Ananya Verma', 'Front Desk Executive', 'reception@vetscall.in', '9820000013', @RoleRecep, @MainClinicID, 0, 0, 1);

-- pharmacist / Pharma@123
IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Username = 'pharmacist')
    INSERT INTO dbo.Users (Username, PasswordHash, PasswordSalt, FullName, Designation, LicenseNumber, Email, Phone, RoleID, DefaultClinicID, IsDoctor, IsPharmacist, IsActive)
    VALUES ('pharmacist', 'GWe0xwLYP+kA7j4tqjDdXq0leCqs/LrZZ0vurbLlMMc=', 'uSLrs2SpGsGt+e+KDwQHmQ==', 'Rohan Kulkarni', 'Head Pharmacist', 'MSPC-88210', 'pharmacy@vetscall.in', '9820000014', @RolePharma, @MainClinicID, 0, 1, 1);

-- tech / Tech@123
IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Username = 'tech')
    INSERT INTO dbo.Users (Username, PasswordHash, PasswordSalt, FullName, Designation, Email, Phone, RoleID, DefaultClinicID, IsDoctor, IsPharmacist, IsActive)
    VALUES ('tech', 'GjYro57rnmMacmGkwRvteEdc5rrKGa8bnzrw1nY5NEk=', 'IxLuLr4fjOBRUtigeBOUFQ==', 'Kavita Joshi', 'Vet Technician', 'tech@vetscall.in', '9820000015', @RoleTech, @MainClinicID, 0, 0, 1);

-- client / Client@123 (Pet Owner Portal Login)
IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Username = 'client')
    INSERT INTO dbo.Users (Username, PasswordHash, PasswordSalt, FullName, Designation, Email, Phone, RoleID, DefaultClinicID, ClientID, IsDoctor, IsPharmacist, IsActive)
    VALUES ('client', 'YlmFuC/ARubAtHYT4GTCasyyceMQYk/G1sl11xjQtYE=', '/RgFtXF+vXfHFqC/4z+T8A==', 'Rahul Sharma', 'Pet Owner', 'rahul.sharma@example.com', '9876543210', @RoleClient, @MainClinicID, @DemoClientID, 0, 0, 1);
GO

-- 5. Assign All Staff Users to All Clinics (populates Site.Master Clinic Dropdown)
INSERT INTO dbo.UserClinicAccess (UserID, ClinicID)
SELECT u.UserID, c.ClinicID
FROM dbo.Users u
CROSS JOIN dbo.Clinics c
INNER JOIN dbo.Roles r ON r.RoleID = u.RoleID
WHERE r.IsStaffRole = 1
  AND NOT EXISTS (
      SELECT 1 FROM dbo.UserClinicAccess uca
      WHERE uca.UserID = u.UserID AND uca.ClinicID = c.ClinicID
  );
GO

-- 6. Seed All 67 AppMenus PermissionKeys Used Across VetsCall.Web Pages
DECLARE @Menus TABLE (PermissionKey NVARCHAR(100), DisplayName NVARCHAR(120), MenuGroup NVARCHAR(60), SortOrder INT);
INSERT INTO @Menus VALUES
('HOME.MESSAGEBOARD.VIEW',     'Message Board',             'Home',          10),
('DASHBOARD.KPI.VIEW',         'Executive KPI Dashboard',   'Dashboard',     20),
('DASHBOARD.PATIENT.VIEW',     'Client/Patient Dashboard',  'Dashboard',     21),
('CLIENT.REGISTER.ADD',        'Client Registration',       'Clients',       30),
('CLIENTS.QUICK.ADD',          'Quick Register',            'Clients',       31),
('CLIENTS.SEARCH.VIEW',        'Global Search',             'Clients',       32),
('PATIENT.REGISTER.ADD',       'Patient Registration',      'Clients',       33),
('APPOINTMENTS.VIEW',          'Appointment View',          'Appointments',  40),
('APPOINTMENTS.BOOK',          'Scheduler / Booking',       'Appointments',  41),
('APPOINTMENTS.ROTA.VIEW',     'Staff Rota Schedule',       'Appointments',  42),
('APPOINTMENTS.PORTAL.VIEW',   'Portal Booking Requests',   'Appointments',  43),
('WAITINGLIST.VIEW',           'Patient Waiting List',      'Appointments',  44),
('EMR.VIEW',                   'EMR Viewer',                'EMR',           50),
('EMR.EDIT',                   'SOAP Editor',               'EMR',           51),
('EMR.TIMELINE.VIEW',          'EMR Timeline',              'EMR',           52),
('EMR.CHARTS.EDIT',            'Exam Eye/Body/Dental',      'EMR',           53),
('EMR.CONSENT.SIGN',           'Digital Consent',           'EMR',           54),
('EMR.TEMPLATES.VIEW',         'Dynamic Form Templates',    'EMR',           55),
('EMR.LIBRARY.SEARCH',         'EMR & Library Search',      'EMR',           56),
('CLINICAL.FORMULARY.VIEW',    'Formulary (ADP)',           'Clinical',      60),
('CLINICAL.CERTIFICATES.VIEW', 'Vaccine Certificates',      'Clinical',      61),
('LABS.VIEW',                  'Pending Labs Queue',        'Labs',          70),
('LABS.TEMPLATES.VIEW',        'Lab Template Builder',      'Labs',          71),
('LABS.OPERATIVE.EDIT',        'Operative Report',          'Labs',          72),
('LABS.ANESTHESIA.EDIT',       'Anesthesia Report',         'Labs',          73),
('BILLING.CATALOG.VIEW',       'Goods & Services Master',   'Billing',       80),
('BILLING.PLAN.EDIT',          'Treatment Plan Builder',    'Billing',       81),
('BILLING.CART.VIEW',          'Cart Staging',              'Billing',       82),
('BILLING.INVOICES.VIEW',      'Open Invoices / Payments',  'Billing',       83),
('BILLING.PAY',                'Invoice Checkout',          'Billing',       84),
('BILLING.OTC.SALE',           'OTC POS Sales',             'Billing',       85),
('BILLING.GST.CONFIG',         'GST Settings',              'Billing',       86),
('FINANCE.RECON.VIEW',         'Deposit Reconciliation',    'Finance',       90),
('FINANCE.AR.VIEW',            'Outstanding Balances',      'Finance',       91),
('FINANCE.NOTES.VIEW',         'Credit / Debit Notes',      'Finance',       92),
('MEMBERSHIP.VIEW',            'Membership Cards',          'Membership',   100),
('MEMBERSHIP.PLANS.VIEW',      'Membership Plans',          'Membership',   101),
('INVENTORY.VIEW',             'Stock Master',              'Inventory',    110),
('INVENTORY.BUYLIST.VIEW',     'Auto Purchase List',        'Inventory',    111),
('INVENTORY.PO.VIEW',          'Purchase Orders',           'Inventory',    112),
('INVENTORY.GRN.ADD',          'GRN Receiving',             'Inventory',    113),
('INVENTORY.SHRINK.VIEW',      'Shrink & Expiry',           'Inventory',    114),
('INVENTORY.CONTROLLED.VIEW',  'Controlled Drug Log',       'Inventory',    115),
('CW.DISPATCH.VIEW',           'CW Dispatch Queue',         'Warehouse',    120),
('CW.TR.VIEW',                 'Transfer Requests',         'Warehouse',    121),
('CW.TO.VIEW',                 'Transfer Orders',           'Warehouse',    122),
('CW.BUDGET.VIEW',             'CW Budgeting',              'Warehouse',    123),
('IPD.CAGES.VIEW',             'Cage Map',                  'Admissions',   130),
('IPD.ADMIT',                  'Admission Form',            'Admissions',   131),
('IPD.FLOWSHEET.VIEW',         'Inpatient Flow Sheet',      'Admissions',   132),
('IPD.FLOWSHEET.EDIT',         'Edit Flow Sheet',           'Admissions',   133),
('IPD.WHITEBOARD.VIEW',        'Ward Whiteboard',           'Admissions',   134),
('COMPLIANCE.VIEW',            'Reminder Tracker',          'Compliance',   140),
('COMPLIANCE.LISTS.VIEW',      'Search Lists',              'Compliance',   141),
('COMM.VIEW',                  'Communications',            'Comm',         150),
('REFERRALS.VIEW',             'Referral Hospitals',        'Referrals',    160),
('REPORTS.VIEW',               'BI Report Catalog',         'Reports',      170),
('REPORTS.GSTR.VIEW',          'GSTR Export',               'Reports',      171),
('WIZARD.USE',                 'How-To Workflow Wizard',    'Wizards',      180),
('ADMIN.ROLES.VIEW',           'Roles & Permissions',       'Admin',        190),
('ADMIN.ROLES.EDIT',           'Configure Roles',           'Admin',        191),
('ADMIN.STAFF.VIEW',           'Staff Management',          'Admin',        192),
('ADMIN.CLINICS.VIEW',         'User-Clinic Mapping',       'Admin',        193),
('ADMIN.CONFIG.VIEW',          'Clinic Parameters',         'Admin',        194),
('ADMIN.EMAIL.VIEW',           'Email Templates',           'Admin',        195),
('ADMIN.SMS.VIEW',             'SMS Templates',             'Admin',        196),
('ADMIN.MASTERS.VIEW',         'Patient Masters',           'Admin',        197);

INSERT INTO dbo.AppMenus (PermissionKey, DisplayName, MenuGroup, SortOrder, IsVisibleInNav)
SELECT m.PermissionKey, m.DisplayName, m.MenuGroup, m.SortOrder, 1
FROM @Menus m
WHERE NOT EXISTS (SELECT 1 FROM dbo.AppMenus a WHERE a.PermissionKey = m.PermissionKey);
GO

-- 7. Grant RolePermissions
-- SuperUser & ClinicOwner: Full Rights on ALL 67 Menus
INSERT INTO dbo.RolePermissions (RoleID, MenuID, CanView, CanAdd, CanEdit, CanDelete, CanApprove)
SELECT r.RoleID, m.MenuID, 1, 1, 1, 1, 1
FROM dbo.Roles r
CROSS JOIN dbo.AppMenus m
WHERE r.RoleName IN ('SuperUser', 'ClinicOwner')
  AND NOT EXISTS (
      SELECT 1 FROM dbo.RolePermissions rp WHERE rp.RoleID = r.RoleID AND rp.MenuID = m.MenuID
  );

-- Doctor: Clinical, EMR, Labs, IPD, Billing Plans, Appointments, Dashboard, Reports
INSERT INTO dbo.RolePermissions (RoleID, MenuID, CanView, CanAdd, CanEdit, CanDelete, CanApprove)
SELECT r.RoleID, m.MenuID, 1, 1, 1, 0, 1
FROM dbo.Roles r
CROSS JOIN dbo.AppMenus m
WHERE r.RoleName = 'Doctor'
  AND m.MenuGroup IN ('Home','Dashboard','Clients','Appointments','EMR','Clinical','Labs','Billing','Admissions','Comm','Referrals','Wizards','Compliance')
  AND NOT EXISTS (
      SELECT 1 FROM dbo.RolePermissions rp WHERE rp.RoleID = r.RoleID AND rp.MenuID = m.MenuID
  );

-- Receptionist: Front Office, Billing Invoices/Payments, Compliance, Membership
INSERT INTO dbo.RolePermissions (RoleID, MenuID, CanView, CanAdd, CanEdit, CanDelete, CanApprove)
SELECT r.RoleID, m.MenuID, 1, 1, 1, 0, 0
FROM dbo.Roles r
CROSS JOIN dbo.AppMenus m
WHERE r.RoleName = 'Receptionist'
  AND m.MenuGroup IN ('Home','Dashboard','Clients','Appointments','Billing','Compliance','Membership','Comm','Wizards')
  AND NOT EXISTS (
      SELECT 1 FROM dbo.RolePermissions rp WHERE rp.RoleID = r.RoleID AND rp.MenuID = m.MenuID
  );

-- Pharmacist: OTC POS, Inventory, Warehouse, Formulary
INSERT INTO dbo.RolePermissions (RoleID, MenuID, CanView, CanAdd, CanEdit, CanDelete, CanApprove)
SELECT r.RoleID, m.MenuID, 1, 1, 1, 0, 0
FROM dbo.Roles r
CROSS JOIN dbo.AppMenus m
WHERE r.RoleName = 'Pharmacist'
  AND (m.MenuGroup IN ('Home','Inventory','Warehouse','Clinical') OR m.PermissionKey IN ('BILLING.OTC.SALE','BILLING.INVOICES.VIEW','BILLING.CATALOG.VIEW'))
  AND NOT EXISTS (
      SELECT 1 FROM dbo.RolePermissions rp WHERE rp.RoleID = r.RoleID AND rp.MenuID = m.MenuID
  );

-- Technician: Labs, IPD Flow Sheets, Waiting List, EMR View
INSERT INTO dbo.RolePermissions (RoleID, MenuID, CanView, CanAdd, CanEdit, CanDelete, CanApprove)
SELECT r.RoleID, m.MenuID, 1, 1, 1, 0, 0
FROM dbo.Roles r
CROSS JOIN dbo.AppMenus m
WHERE r.RoleName = 'Technician'
  AND (m.MenuGroup IN ('Home','Labs','Admissions') OR m.PermissionKey IN ('WAITINGLIST.VIEW','EMR.VIEW','EMR.TIMELINE.VIEW','DASHBOARD.PATIENT.VIEW'))
  AND NOT EXISTS (
      SELECT 1 FROM dbo.RolePermissions rp WHERE rp.RoleID = r.RoleID AND rp.MenuID = m.MenuID
  );
GO

-- 8. Seed Welcome Messages on Message Board
DECLARE @MainClinicID INT = (SELECT TOP 1 ClinicID FROM dbo.Clinics WHERE ClinicCode = 'VC-MUM');
DECLARE @DemoClientID INT = (SELECT TOP 1 ClientID FROM dbo.Clients WHERE ClientCode = 'CL-DEMO-001');
DECLARE @DemoPetID INT = (SELECT TOP 1 PatientID FROM dbo.Patients WHERE PatientCode = 'PT-DEMO-001');

IF NOT EXISTS (SELECT 1 FROM dbo.MessageBoardEntries WHERE BodyText LIKE 'Welcome to Vets Call%')
BEGIN
    INSERT INTO dbo.MessageBoardEntries (ClinicID, Scope, SenderName, RecipientScope, BodyText, ActionRequired, IsHidden)
    VALUES (@MainClinicID, 'PUBLIC', 'System Administrator', 'All', 'Welcome to Vets Call! Demo clinics, roles, permissions, and staff logins are ready to use.', 0, 0);

    INSERT INTO dbo.MessageBoardEntries (ClinicID, Scope, ClientID, PatientID, SenderName, RecipientScope, BodyText, ActionRequired, IsHidden)
    VALUES (@MainClinicID, 'PORTAL', @DemoClientID, @DemoPetID, 'Rahul Sharma', 'Front Desk', 'Hi Doctor, please confirm Bruno''s annual vaccination booster slot for this Saturday.', 1, 0);
END
GO



-- >>> 11_Integrations_Gateways_Zoom_Accounting.sql

-- ============================================================================
-- Vets Call Enterprise Practice Management (MS SQL Server 2019/2022)
-- File: 11_Integrations_Gateways_Zoom_Accounting.sql
-- Covers:
--   1. Live Messaging Gateways (SMTP Email, Twilio SMS, WhatsApp Cloud API)
--   2. Zoom Video Consultation Sessions (Server-to-Server OAuth Meetings)
--   3. Accounting Sync Logs (Tally Prime XML & QuickBooks Online)
-- Safe to run multiple times (idempotent checks).
-- ============================================================================
USE VetsCallDB;
GO

-- 1. Outbound Message Queue & Delivery Audit Log (Email / SMS / WhatsApp)
IF OBJECT_ID('dbo.OutboundMessageLogs', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.OutboundMessageLogs (
        LogID               BIGINT IDENTITY(1,1) PRIMARY KEY,
        ClinicID            INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
        ClientID            INT NULL REFERENCES dbo.Clients(ClientID),
        Channel             NVARCHAR(15) NOT NULL CHECK (Channel IN ('EMAIL','SMS','WHATSAPP')),
        Recipient           NVARCHAR(180) NOT NULL, -- Email address or E.164 phone number (+91...)
        SubjectLine         NVARCHAR(250) NULL,
        BodyText            NVARCHAR(MAX) NOT NULL,
        TemplateCode        NVARCHAR(60) NULL,
        SendStatus          NVARCHAR(15) NOT NULL DEFAULT 'PENDING'
                            CHECK (SendStatus IN ('PENDING','SENT','FAILED')),
        ExternalMessageId   NVARCHAR(120) NULL, -- Twilio SID / WhatsApp wamid / SMTP id
        ProviderResponse    NVARCHAR(MAX) NULL,
        AttemptCount        INT NOT NULL DEFAULT 0,
        CreatedBy           INT NULL REFERENCES dbo.Users(UserID),
        CreatedAt           DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
        SentAt              DATETIME2 NULL
    );
    CREATE INDEX IX_OutboundMsg_Queue ON dbo.OutboundMessageLogs(ClinicID, SendStatus, CreatedAt DESC);
END
GO

-- 2. Zoom Video Consultation Sessions (Linked to dbo.Appointments)
IF OBJECT_ID('dbo.VideoConsultSessions', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.VideoConsultSessions (
        SessionID           BIGINT IDENTITY(1,1) PRIMARY KEY,
        AppointmentID       BIGINT NOT NULL REFERENCES dbo.Appointments(AppointmentID),
        ClinicID            INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
        ProviderName        NVARCHAR(20) NOT NULL DEFAULT 'ZOOM',
        ZoomMeetingId       NVARCHAR(60) NOT NULL,
        Topic               NVARCHAR(200) NOT NULL,
        JoinUrl             NVARCHAR(500) NOT NULL,
        StartUrl            NVARCHAR(1000) NULL, -- Host URL for Veterinarian
        Passcode            NVARCHAR(40) NULL,
        DurationMins        INT NOT NULL DEFAULT 20,
        ScheduledStartUtc   DATETIME2 NOT NULL,
        Status              NVARCHAR(20) NOT NULL DEFAULT 'SCHEDULED'
                            CHECK (Status IN ('SCHEDULED','STARTED','COMPLETED','CANCELLED')),
        CreatedBy           INT NULL REFERENCES dbo.Users(UserID),
        CreatedAt           DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
    );
    CREATE INDEX IX_VideoSessions_Appt ON dbo.VideoConsultSessions(AppointmentID);
END
GO

-- 3. Accounting Sync Audit Log (Tally Prime XML & QuickBooks Online)
IF OBJECT_ID('dbo.AccountingSyncLogs', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.AccountingSyncLogs (
        SyncLogID           BIGINT IDENTITY(1,1) PRIMARY KEY,
        ClinicID            INT NOT NULL REFERENCES dbo.Clinics(ClinicID),
        InvoiceID           BIGINT NULL REFERENCES dbo.Invoices(InvoiceID),
        Platform            NVARCHAR(20) NOT NULL CHECK (Platform IN ('TALLY_XML','QUICKBOOKS')),
        SyncMode            NVARCHAR(20) NOT NULL CHECK (SyncMode IN ('EXPORT','LIVE_PUSH')),
        ExternalVoucherNo   NVARCHAR(120) NULL,
        SyncStatus          NVARCHAR(15) NOT NULL CHECK (SyncStatus IN ('SUCCESS','FAILED')),
        RequestPayload      NVARCHAR(MAX) NULL,
        ResponseMessage     NVARCHAR(MAX) NULL,
        SyncedBy            INT NULL REFERENCES dbo.Users(UserID),
        SyncedAt            DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
    );
    CREATE INDEX IX_AccountingSync_Clinic ON dbo.AccountingSyncLogs(ClinicID, Platform, SyncedAt DESC);
END
GO

-- 4. Stored Procedure: Queue Outbound Message
CREATE OR ALTER PROCEDURE dbo.usp_QueueOutboundMessage
    @ClinicID       INT,
    @ClientID       INT = NULL,
    @Channel        NVARCHAR(15),
    @Recipient      NVARCHAR(180),
    @SubjectLine    NVARCHAR(250) = NULL,
    @BodyText       NVARCHAR(MAX),
    @TemplateCode   NVARCHAR(60) = NULL,
    @CreatedBy      INT = NULL,
    @OutLogID       BIGINT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.OutboundMessageLogs
        (ClinicID, ClientID, Channel, Recipient, SubjectLine, BodyText, TemplateCode, SendStatus, CreatedBy)
    VALUES
        (@ClinicID, @ClientID, UPPER(@Channel), @Recipient, @SubjectLine, @BodyText, @TemplateCode, 'PENDING', @CreatedBy);
    SET @OutLogID = SCOPE_IDENTITY();
END
GO

-- 5. Stored Procedure: Fetch Pending/Retryable Outbound Messages
CREATE OR ALTER PROCEDURE dbo.usp_GetPendingOutboundMessages
    @ClinicID   INT,
    @TopCount   INT = 25
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (@TopCount)
        LogID, ClinicID, ClientID, Channel, Recipient, SubjectLine, BodyText,
        TemplateCode, SendStatus, AttemptCount, CreatedAt
    FROM dbo.OutboundMessageLogs
    WHERE ClinicID = @ClinicID
      AND SendStatus IN ('PENDING','FAILED')
      AND AttemptCount < 5
    ORDER BY CreatedAt ASC;
END
GO

-- 6. Seed AppMenus PermissionKeys & Grant to SuperUser/ClinicOwner/Doctor/Receptionist
DECLARE @IntMenus TABLE (PermissionKey NVARCHAR(100), DisplayName NVARCHAR(120), MenuGroup NVARCHAR(60), SortOrder INT);
INSERT INTO @IntMenus VALUES
('COMM.GATEWAYS.CONFIG',      'Messaging Gateway Settings', 'Comm',          151),
('COMM.QUEUE.VIEW',           'Outbound Message Queue',     'Comm',          152),
('APPOINTMENTS.VIDEO.MANAGE', 'Zoom Video Consultations',   'Appointments',   45),
('FINANCE.ACCOUNTING.SYNC',   'Tally / QuickBooks Sync',    'Finance',        93);

INSERT INTO dbo.AppMenus (PermissionKey, DisplayName, MenuGroup, SortOrder, IsVisibleInNav)
SELECT m.PermissionKey, m.DisplayName, m.MenuGroup, m.SortOrder, 1
FROM @IntMenus m
WHERE NOT EXISTS (SELECT 1 FROM dbo.AppMenus a WHERE a.PermissionKey = m.PermissionKey);

INSERT INTO dbo.RolePermissions (RoleID, MenuID, CanView, CanAdd, CanEdit, CanDelete, CanApprove)
SELECT r.RoleID, m.MenuID, 1, 1, 1, 1, 1
FROM dbo.Roles r
CROSS JOIN dbo.AppMenus m
WHERE r.RoleName IN ('SuperUser', 'ClinicOwner')
  AND m.PermissionKey IN ('COMM.GATEWAYS.CONFIG','COMM.QUEUE.VIEW','APPOINTMENTS.VIDEO.MANAGE','FINANCE.ACCOUNTING.SYNC')
  AND NOT EXISTS (SELECT 1 FROM dbo.RolePermissions rp WHERE rp.RoleID = r.RoleID AND rp.MenuID = m.MenuID);

INSERT INTO dbo.RolePermissions (RoleID, MenuID, CanView, CanAdd, CanEdit, CanDelete, CanApprove)
SELECT r.RoleID, m.MenuID, 1, 1, 1, 0, 0
FROM dbo.Roles r
CROSS JOIN dbo.AppMenus m
WHERE r.RoleName = 'Doctor'
  AND m.PermissionKey IN ('APPOINTMENTS.VIDEO.MANAGE','COMM.QUEUE.VIEW')
  AND NOT EXISTS (SELECT 1 FROM dbo.RolePermissions rp WHERE rp.RoleID = r.RoleID AND rp.MenuID = m.MenuID);

INSERT INTO dbo.RolePermissions (RoleID, MenuID, CanView, CanAdd, CanEdit, CanDelete, CanApprove)
SELECT r.RoleID, m.MenuID, 1, 1, 0, 0, 0
FROM dbo.Roles r
CROSS JOIN dbo.AppMenus m
WHERE r.RoleName = 'Receptionist'
  AND m.PermissionKey IN ('APPOINTMENTS.VIDEO.MANAGE','COMM.QUEUE.VIEW')
  AND NOT EXISTS (SELECT 1 FROM dbo.RolePermissions rp WHERE rp.RoleID = r.RoleID AND rp.MenuID = m.MenuID);
GO



-- >>> 12_SaaS_MultiTenant_Subscriptions.sql

-- ============================================================================
-- Vets Call Enterprise Practice Management (MS SQL Server 2019/2022)
-- File: 12_SaaS_MultiTenant_Subscriptions.sql
-- Purpose: Multi-Tenant SaaS Subscriptions, Separate SaaS Platform Admin,
--          Unified Hospital & 14-Day Trial Registration, Unique Tenant Code,
--          Per-Tenant Isolation & Branch Quotas.
-- Safe to run multiple times (idempotent checks).
--
-- SEPARATE SAAS PLATFORM ADMIN LOGIN:
--   URL      : /Pages/SaaS/AdminLogin.aspx
--   Username : saasadmin
--   Password : SaasAdmin@123
--   Role     : SaaSAdmin (Manages all hospitals/clinics & 14-day trials)
--
-- EXISTING DEMO HOSPITAL LOGIN (TenantCode: TEN-0001):
--   URL      : /Login.aspx
--   Code     : TEN-0001 (optional for legacy demo admin)
--   Username : owner   | Password : Owner@123
-- ============================================================================
USE VetsCallDB;
GO

-- 0. Unique Tenant Code Sequence (Guarantees VC-YYYY-1001, VC-YYYY-1002...)
IF OBJECT_ID('dbo.seq_TenantCode', 'SO') IS NULL
    CREATE SEQUENCE dbo.seq_TenantCode AS INT START WITH 1001 INCREMENT BY 1 NO CYCLE;
GO

-- 1. SaaS Subscription Plans
IF OBJECT_ID('dbo.SaaSPlans', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.SaaSPlans (
        PlanID                  INT IDENTITY(1,1) PRIMARY KEY,
        PlanCode                NVARCHAR(30)  NOT NULL UNIQUE, -- TRIAL, STARTER, GROWTH, ENTERPRISE
        PlanName                NVARCHAR(80)  NOT NULL,
        MonthlyPriceInr         DECIMAL(10,2) NOT NULL DEFAULT 0,
        YearlyPriceInr          DECIMAL(10,2) NOT NULL DEFAULT 0,
        MaxClinics              INT NOT NULL DEFAULT 1,
        MaxUsers                INT NOT NULL DEFAULT 5,
        MaxPatients             INT NOT NULL DEFAULT 2000,
        MonthlyMsgQuota         INT NOT NULL DEFAULT 500,
        HasZoomVideo            BIT NOT NULL DEFAULT 0,
        HasAccountingSync       BIT NOT NULL DEFAULT 0,
        HasCentralWarehouse     BIT NOT NULL DEFAULT 0,
        HasIpdWard              BIT NOT NULL DEFAULT 0,
        IsActive                BIT NOT NULL DEFAULT 1,
        CreatedAt               DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
    );
END
GO

-- 2. SaaS Tenants (1 Tenant = 1 Hospital/Clinic Group; holds BOTH Admin-added & 14-Day Trial entries)
IF OBJECT_ID('dbo.Tenants', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Tenants (
        TenantID                INT IDENTITY(1,1) PRIMARY KEY,
        ClinicGroupID           INT NOT NULL UNIQUE REFERENCES dbo.ClinicGroups(ClinicGroupID),
        TenantCode              NVARCHAR(30)  NOT NULL UNIQUE,
        SubdomainSlug           NVARCHAR(60)  NOT NULL UNIQUE,
        PlanID                  INT NOT NULL REFERENCES dbo.SaaSPlans(PlanID),
        SubscriptionStatus      NVARCHAR(20)  NOT NULL DEFAULT 'TRIAL'
                                CHECK (SubscriptionStatus IN ('TRIAL','ACTIVE','PAST_DUE','SUSPENDED','CANCELLED')),
        BillingCycle            NVARCHAR(10)  NOT NULL DEFAULT 'MONTHLY'
                                CHECK (BillingCycle IN ('MONTHLY','YEARLY')),
        RegistrationSource      NVARCHAR(20)  NOT NULL DEFAULT 'ADMIN'
                                CHECK (RegistrationSource IN ('ADMIN','SELF_TRIAL')),
        OwnerName               NVARCHAR(120) NOT NULL,
        OwnerEmail              NVARCHAR(150) NOT NULL,
        OwnerPhone              NVARCHAR(30)  NULL,
        CompanyGSTIN            NVARCHAR(20)  NULL,
        DrugLicenseNo           NVARCHAR(50)  NULL,
        LogoPath                NVARCHAR(300) NULL,
        AddressLine1            NVARCHAR(250) NULL,
        City                    NVARCHAR(100) NULL,
        StateName               NVARCHAR(100) NULL,
        StateCode               NVARCHAR(10)  NULL,
        ZipCode                 NVARCHAR(20)  NULL,
        Website                 NVARCHAR(200) NULL,
        MaxUsersOverride        INT NULL,
        MaxClinicsOverride      INT NULL,
        InitialAdminUsername    NVARCHAR(80)  NULL,
        MustChangePassword      BIT NOT NULL DEFAULT 0,
        TrialEndsAt             DATETIME2 NULL,
        CurrentPeriodStart      DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
        CurrentPeriodEnd        DATETIME2 NOT NULL,
        ExternalCustomerId      NVARCHAR(100) NULL,
        CreatedByAdminUserID    INT NULL REFERENCES dbo.Users(UserID),
        CreatedAt               DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
        UpdatedAt               DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
    );
    CREATE INDEX IX_Tenants_Status ON dbo.Tenants(SubscriptionStatus, CurrentPeriodEnd);
    CREATE INDEX IX_Tenants_Source ON dbo.Tenants(RegistrationSource, CreatedAt DESC);
END
GO

-- Idempotent column upgrades for existing databases created with older script 12
IF COL_LENGTH('dbo.Tenants', 'RegistrationSource') IS NULL
    ALTER TABLE dbo.Tenants ADD RegistrationSource NVARCHAR(20) NOT NULL CONSTRAINT DF_Tenants_RegSource DEFAULT 'ADMIN';
IF COL_LENGTH('dbo.Tenants', 'DrugLicenseNo') IS NULL
    ALTER TABLE dbo.Tenants ADD DrugLicenseNo NVARCHAR(50) NULL;
IF COL_LENGTH('dbo.Tenants', 'LogoPath') IS NULL
    ALTER TABLE dbo.Tenants ADD LogoPath NVARCHAR(300) NULL;
IF COL_LENGTH('dbo.Tenants', 'AddressLine1') IS NULL
    ALTER TABLE dbo.Tenants ADD AddressLine1 NVARCHAR(250) NULL;
IF COL_LENGTH('dbo.Tenants', 'City') IS NULL
    ALTER TABLE dbo.Tenants ADD City NVARCHAR(100) NULL;
IF COL_LENGTH('dbo.Tenants', 'StateName') IS NULL
    ALTER TABLE dbo.Tenants ADD StateName NVARCHAR(100) NULL;
IF COL_LENGTH('dbo.Tenants', 'StateCode') IS NULL
    ALTER TABLE dbo.Tenants ADD StateCode NVARCHAR(10) NULL;
IF COL_LENGTH('dbo.Tenants', 'ZipCode') IS NULL
    ALTER TABLE dbo.Tenants ADD ZipCode NVARCHAR(20) NULL;
IF COL_LENGTH('dbo.Tenants', 'Website') IS NULL
    ALTER TABLE dbo.Tenants ADD Website NVARCHAR(200) NULL;
IF COL_LENGTH('dbo.Tenants', 'MaxUsersOverride') IS NULL
    ALTER TABLE dbo.Tenants ADD MaxUsersOverride INT NULL;
IF COL_LENGTH('dbo.Tenants', 'MaxClinicsOverride') IS NULL
    ALTER TABLE dbo.Tenants ADD MaxClinicsOverride INT NULL;
IF COL_LENGTH('dbo.Tenants', 'InitialAdminUsername') IS NULL
    ALTER TABLE dbo.Tenants ADD InitialAdminUsername NVARCHAR(80) NULL;
IF COL_LENGTH('dbo.Tenants', 'MustChangePassword') IS NULL
    ALTER TABLE dbo.Tenants ADD MustChangePassword BIT NOT NULL CONSTRAINT DF_Tenants_MustPwd DEFAULT 0;
IF COL_LENGTH('dbo.Tenants', 'CreatedByAdminUserID') IS NULL
    ALTER TABLE dbo.Tenants ADD CreatedByAdminUserID INT NULL;
GO

-- 3. SaaS Subscription Invoices (Platform -> Tenant, 18% GST)
IF OBJECT_ID('dbo.TenantInvoices', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.TenantInvoices (
        TenantInvoiceID         BIGINT IDENTITY(1,1) PRIMARY KEY,
        InvoiceNumber           NVARCHAR(40)  NOT NULL UNIQUE,
        TenantID                INT NOT NULL REFERENCES dbo.Tenants(TenantID),
        PlanID                  INT NOT NULL REFERENCES dbo.SaaSPlans(PlanID),
        BillingCycle            NVARCHAR(10)  NOT NULL,
        PeriodStart             DATE NOT NULL,
        PeriodEnd               DATE NOT NULL,
        SubtotalAmount          DECIMAL(12,2) NOT NULL,
        GstAmount               DECIMAL(12,2) NOT NULL, -- 18% SAC 998314
        TotalAmount             DECIMAL(12,2) NOT NULL,
        PaymentStatus           NVARCHAR(15)  NOT NULL DEFAULT 'UNPAID'
                                CHECK (PaymentStatus IN ('UNPAID','PAID','VOID')),
        PaymentRef              NVARCHAR(100) NULL,
        PaidAt                  DATETIME2 NULL,
        CreatedBy               INT NULL REFERENCES dbo.Users(UserID),
        CreatedAt               DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
    );
END
GO

-- 4. Seed Default SaaS Plans (Including 14-Day Free Trial Plan)
IF NOT EXISTS (SELECT 1 FROM dbo.SaaSPlans WHERE PlanCode = 'TRIAL')
    INSERT INTO dbo.SaaSPlans (PlanCode, PlanName, MonthlyPriceInr, YearlyPriceInr, MaxClinics, MaxUsers, MaxPatients, MonthlyMsgQuota, HasZoomVideo, HasAccountingSync, HasCentralWarehouse, HasIpdWard)
    VALUES ('TRIAL', '14-Day Free Trial', 0.00, 0.00, 2, 5, 1000, 100, 1, 1, 0, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.SaaSPlans WHERE PlanCode = 'STARTER')
    INSERT INTO dbo.SaaSPlans (PlanCode, PlanName, MonthlyPriceInr, YearlyPriceInr, MaxClinics, MaxUsers, MaxPatients, MonthlyMsgQuota, HasZoomVideo, HasAccountingSync, HasCentralWarehouse, HasIpdWard)
    VALUES ('STARTER', 'Starter Clinic', 1499.00, 14990.00, 1, 5, 2500, 500, 0, 0, 0, 0);

IF NOT EXISTS (SELECT 1 FROM dbo.SaaSPlans WHERE PlanCode = 'GROWTH')
    INSERT INTO dbo.SaaSPlans (PlanCode, PlanName, MonthlyPriceInr, YearlyPriceInr, MaxClinics, MaxUsers, MaxPatients, MonthlyMsgQuota, HasZoomVideo, HasAccountingSync, HasCentralWarehouse, HasIpdWard)
    VALUES ('GROWTH', 'Growth Multi-Clinic', 3999.00, 39990.00, 3, 20, 15000, 3000, 1, 1, 0, 1);

IF NOT EXISTS (SELECT 1 FROM dbo.SaaSPlans WHERE PlanCode = 'ENTERPRISE')
    INSERT INTO dbo.SaaSPlans (PlanCode, PlanName, MonthlyPriceInr, YearlyPriceInr, MaxClinics, MaxUsers, MaxPatients, MonthlyMsgQuota, HasZoomVideo, HasAccountingSync, HasCentralWarehouse, HasIpdWard)
    VALUES ('ENTERPRISE', 'Enterprise Hospital & CW', 8999.00, 89990.00, 25, 200, 200000, 25000, 1, 1, 1, 1);
GO

-- 5. Link Existing Vets Call Hospital Group as Demo Tenant #1 (ACTIVE Enterprise)
DECLARE @DemoGroupID INT = (SELECT TOP 1 ClinicGroupID FROM dbo.ClinicGroups ORDER BY ClinicGroupID ASC);
DECLARE @EntPlanID INT = (SELECT TOP 1 PlanID FROM dbo.SaaSPlans WHERE PlanCode = 'ENTERPRISE');

IF @DemoGroupID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.Tenants WHERE ClinicGroupID = @DemoGroupID)
BEGIN
    INSERT INTO dbo.Tenants
        (ClinicGroupID, TenantCode, SubdomainSlug, PlanID, SubscriptionStatus, BillingCycle, RegistrationSource,
         OwnerName, OwnerEmail, OwnerPhone, CompanyGSTIN, AddressLine1, City, StateName, StateCode, ZipCode,
         InitialAdminUsername, TrialEndsAt, CurrentPeriodStart, CurrentPeriodEnd)
    VALUES
        (@DemoGroupID, 'TEN-0001', 'vc-demo', @EntPlanID, 'ACTIVE', 'YEARLY', 'ADMIN',
         'Dr. Arjun Mehta', 'owner@vetscall.in', '9820000011', '27AABCV1234F1Z5',
         '101 Bandra Kurla Complex', 'Mumbai', 'Maharashtra', '27', '400051',
         'owner', DATEADD(DAY, 14, SYSUTCDATETIME()), SYSUTCDATETIME(), DATEADD(YEAR, 1, SYSUTCDATETIME()));
END
GO

-- 6. Unified Provisioning SP (Used by BOTH SaaS Admin Registration AND 14-Day Self-Trial!)
CREATE OR ALTER PROCEDURE dbo.usp_ProvisionNewTenant
    @ClinicName             NVARCHAR(150),
    @SubdomainSlug          NVARCHAR(60),
    @AddressLine1           NVARCHAR(250) = NULL,
    @City                   NVARCHAR(100) = NULL,
    @StateName              NVARCHAR(100) = NULL,
    @StateCode              NVARCHAR(10)  = '27',
    @ZipCode                NVARCHAR(20)  = NULL,
    @Website                NVARCHAR(200) = NULL,
    @LogoPath               NVARCHAR(300) = NULL,
    @OwnerName              NVARCHAR(120),
    @OwnerEmail             NVARCHAR(150),
    @OwnerPhone             NVARCHAR(30)  = NULL,
    @CompanyGSTIN           NVARCHAR(20)  = NULL,
    @DrugLicenseNo          NVARCHAR(50)  = NULL,
    @PlanID                 INT,
    @BillingCycle           NVARCHAR(10)  = 'MONTHLY',
    @RegistrationSource     NVARCHAR(20)  = 'SELF_TRIAL',   -- 'ADMIN' or 'SELF_TRIAL'
    @SubscriptionStatus     NVARCHAR(20)  = 'TRIAL',        -- 'ACTIVE' or 'TRIAL'
    @ValidityDays           INT           = 14,
    @MaxUsersOverride       INT           = NULL,
    @MaxClinicsOverride     INT           = NULL,
    @CreatedByAdminUserID   INT           = NULL,
    @MustChangePassword     BIT           = 0,
    @AdminUsername          NVARCHAR(80),
    @PasswordHash           NVARCHAR(256),
    @PasswordSalt           NVARCHAR(128),
    @OutTenantID            INT OUTPUT,
    @OutClinicID            INT OUTPUT,
    @OutTenantCode          NVARCHAR(30) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @ValidityDays IS NULL OR @ValidityDays < 1 SET @ValidityDays = 14;
    IF @RegistrationSource NOT IN ('ADMIN','SELF_TRIAL') SET @RegistrationSource = 'SELF_TRIAL';
    IF @SubscriptionStatus NOT IN ('TRIAL','ACTIVE','PAST_DUE','SUSPENDED','CANCELLED') SET @SubscriptionStatus = 'TRIAL';

    SET @SubdomainSlug = LOWER(LTRIM(RTRIM(@SubdomainSlug)));
    SET @AdminUsername = LTRIM(RTRIM(@AdminUsername));

    IF EXISTS (SELECT 1 FROM dbo.Tenants WHERE SubdomainSlug = @SubdomainSlug)
    BEGIN
        RAISERROR('This workspace slug is already taken. Choose a different code/slug.', 16, 1);
        RETURN;
    END

    IF EXISTS (SELECT 1 FROM dbo.Users WHERE Username = @AdminUsername)
    BEGIN
        RAISERROR('This admin username already exists. Choose a different username.', 16, 1);
        RETURN;
    END

    BEGIN TRAN;
        DECLARE @GroupID INT, @ClinicID INT, @TenantID INT, @UserID INT;
        DECLARE @OwnerRoleID INT = (SELECT TOP 1 RoleID FROM dbo.Roles WHERE RoleName = 'ClinicOwner');
        IF @OwnerRoleID IS NULL
            SET @OwnerRoleID = (SELECT TOP 1 RoleID FROM dbo.Roles WHERE IsStaffRole = 1 ORDER BY RoleID ASC);

        DECLARE @SeqVal INT = NEXT VALUE FOR dbo.seq_TenantCode;
        DECLARE @YearStr NVARCHAR(4) = CAST(YEAR(GETUTCDATE()) AS NVARCHAR(4));
        DECLARE @TenantCode NVARCHAR(30) = CONCAT('VC-', @YearStr, '-', RIGHT('0000' + CAST(@SeqVal AS NVARCHAR(10)), 4));
        DECLARE @ClinicCode NVARCHAR(20) = CONCAT('CL-', RIGHT('0000' + CAST(@SeqVal AS NVARCHAR(10)), 4), '-01');

        -- Create Isolated Hospital / Clinic Group
        INSERT INTO dbo.ClinicGroups (GroupName, LogoPath, AddressLine1, City, StateCode, CountryCode, Phone, Email, Website, IsActive)
        VALUES (@ClinicName, @LogoPath, @AddressLine1, @City, ISNULL(NULLIF(@StateCode, ''), '27'), 'IN', @OwnerPhone, @OwnerEmail, @Website, 1);
        SET @GroupID = SCOPE_IDENTITY();

        -- Create Main Clinic Branch under the Group
        INSERT INTO dbo.Clinics
            (ClinicGroupID, ClinicCode, ClinicName, AddressLine1, City, StateName, StateCode, ZipCode,
             Phone, Email, CurrencyCode, GSTIN, DrugLicenseNo, IsActive)
        VALUES
            (@GroupID, @ClinicCode, @ClinicName, @AddressLine1, @City, @StateName,
             ISNULL(NULLIF(@StateCode, ''), '27'), @ZipCode, @OwnerPhone, @OwnerEmail, 'INR',
             @CompanyGSTIN, @DrugLicenseNo, 1);
        SET @ClinicID = SCOPE_IDENTITY();

        -- Create Unified Tenant Entry (BOTH Admin-added AND 14-Day Self-Trial!)
        INSERT INTO dbo.Tenants
            (ClinicGroupID, TenantCode, SubdomainSlug, PlanID, SubscriptionStatus, BillingCycle, RegistrationSource,
             OwnerName, OwnerEmail, OwnerPhone, CompanyGSTIN, DrugLicenseNo, LogoPath,
             AddressLine1, City, StateName, StateCode, ZipCode, Website,
             MaxUsersOverride, MaxClinicsOverride, InitialAdminUsername, MustChangePassword,
             TrialEndsAt, CurrentPeriodStart, CurrentPeriodEnd, CreatedByAdminUserID)
        VALUES
            (@GroupID, @TenantCode, @SubdomainSlug, @PlanID, @SubscriptionStatus, @BillingCycle, @RegistrationSource,
             @OwnerName, @OwnerEmail, @OwnerPhone, @CompanyGSTIN, @DrugLicenseNo, @LogoPath,
             @AddressLine1, @City, @StateName, ISNULL(NULLIF(@StateCode, ''), '27'), @ZipCode, @Website,
             @MaxUsersOverride, @MaxClinicsOverride, @AdminUsername, @MustChangePassword,
             CASE WHEN @SubscriptionStatus = 'TRIAL' THEN DATEADD(DAY, @ValidityDays, SYSUTCDATETIME()) ELSE NULL END,
             SYSUTCDATETIME(),
             DATEADD(DAY, @ValidityDays, SYSUTCDATETIME()),
             @CreatedByAdminUserID);
        SET @TenantID = SCOPE_IDENTITY();

        -- Create Clinic Owner Login Account (Hashed PBKDF2-HMAC-SHA256)
        INSERT INTO dbo.Users
            (Username, PasswordHash, PasswordSalt, FullName, Designation, Email, Phone, RoleID, DefaultClinicID, IsDoctor, IsActive)
        VALUES
            (@AdminUsername, @PasswordHash, @PasswordSalt, @OwnerName, 'Clinic Owner', @OwnerEmail, @OwnerPhone, @OwnerRoleID, @ClinicID, 1, 1);
        SET @UserID = SCOPE_IDENTITY();

        INSERT INTO dbo.UserClinicAccess (UserID, ClinicID) VALUES (@UserID, @ClinicID);

        -- Seed Baseline Clinic Parameters
        INSERT INTO dbo.ClinicParameters (ClinicID, ParamKey, ParamValue, ParamGroup, Description, UpdatedBy)
        VALUES
            (@ClinicID, 'EMR.LOCK_HOURS', '72', 'SOAP', 'Medico-legal lock window (hours)', @UserID),
            (@ClinicID, 'GST.AUTO_SPLIT_ENABLED', 'true', 'Financial', 'Split Services SAC and Goods HSN invoices', @UserID),
            (@ClinicID, 'TENANT.CODE', @TenantCode, 'SaaS', 'Unique SaaS Tenant Code', @UserID);

        SET @OutTenantID = @TenantID;
        SET @OutClinicID = @ClinicID;
        SET @OutTenantCode = @TenantCode;
    COMMIT TRAN;
END
GO

-- 7. Stored Procedure: Add Additional Branch Under Same Tenant (Strict Quota & Isolation)
CREATE OR ALTER PROCEDURE dbo.usp_AddTenantBranch
    @ClinicGroupID  INT,
    @OwnerUserID    INT,
    @BranchName     NVARCHAR(150),
    @AddressLine1   NVARCHAR(250) = NULL,
    @City           NVARCHAR(100) = NULL,
    @StateName      NVARCHAR(100) = NULL,
    @StateCode      NVARCHAR(10)  = '27',
    @ZipCode        NVARCHAR(20)  = NULL,
    @Phone          NVARCHAR(30)  = NULL,
    @Email          NVARCHAR(150) = NULL,
    @GSTIN          NVARCHAR(20)  = NULL,
    @DrugLicenseNo  NVARCHAR(50)  = NULL,
    @OutClinicID    INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @MaxClinics INT, @UsedClinics INT, @TenantCode NVARCHAR(30);

    SELECT TOP 1
        @TenantCode = t.TenantCode,
        @MaxClinics = COALESCE(t.MaxClinicsOverride, p.MaxClinics)
    FROM dbo.Tenants t
    INNER JOIN dbo.SaaSPlans p ON p.PlanID = t.PlanID
    WHERE t.ClinicGroupID = @ClinicGroupID;

    IF @MaxClinics IS NULL
    BEGIN
        RAISERROR('No active tenant found for this clinic group.', 16, 1);
        RETURN;
    END

    SELECT @UsedClinics = COUNT(*) FROM dbo.Clinics WHERE ClinicGroupID = @ClinicGroupID AND IsActive = 1;
    IF @UsedClinics >= @MaxClinics
    BEGIN
        RAISERROR('Branch clinic limit reached for your SaaS plan. Contact SaaS Admin to increase Max Branches.', 16, 1);
        RETURN;
    END

    BEGIN TRAN;
        DECLARE @BranchNum INT = (SELECT COUNT(*) + 1 FROM dbo.Clinics WHERE ClinicGroupID = @ClinicGroupID);
        DECLARE @CodeBase NVARCHAR(12) = RIGHT(REPLACE(ISNULL(@TenantCode, 'CL00'), '-', ''), 8);
        DECLARE @BranchCode NVARCHAR(20) = CONCAT(@CodeBase, '-B', RIGHT('00' + CAST(@BranchNum AS NVARCHAR(5)), 2));

        INSERT INTO dbo.Clinics
            (ClinicGroupID, ClinicCode, ClinicName, AddressLine1, City, StateName, StateCode, ZipCode,
             Phone, Email, CurrencyCode, GSTIN, DrugLicenseNo, IsActive)
        VALUES
            (@ClinicGroupID, @BranchCode, @BranchName, @AddressLine1, @City, @StateName,
             ISNULL(NULLIF(@StateCode, ''), '27'), @ZipCode, @Phone, @Email, 'INR', @GSTIN, @DrugLicenseNo, 1);
        SET @OutClinicID = SCOPE_IDENTITY();

        -- Automatically grant Clinic Owner access to the newly added branch
        INSERT INTO dbo.UserClinicAccess (UserID, ClinicID)
        SELECT DISTINCT u.UserID, @OutClinicID
        FROM dbo.Users u
        INNER JOIN dbo.Clinics c ON c.ClinicID = u.DefaultClinicID
        INNER JOIN dbo.Roles r ON r.RoleID = u.RoleID
        WHERE c.ClinicGroupID = @ClinicGroupID
          AND (u.UserID = @OwnerUserID OR r.RoleName = 'ClinicOwner')
          AND NOT EXISTS (SELECT 1 FROM dbo.UserClinicAccess x WHERE x.UserID = u.UserID AND x.ClinicID = @OutClinicID);
    COMMIT TRAN;
END
GO

-- 8. Stored Procedure: Check Tenant Subscription, Quotas & Expiry Access
CREATE OR ALTER PROCEDURE dbo.usp_CheckTenantAccess
    @ClinicID   INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 1
        t.TenantID,
        t.ClinicGroupID,
        t.TenantCode,
        t.SubdomainSlug,
        cg.GroupName,
        t.LogoPath,
        t.RegistrationSource,
        t.SubscriptionStatus,
        p.PlanCode,
        p.PlanName,
        COALESCE(t.MaxUsersOverride, p.MaxUsers) AS EffectiveMaxUsers,
        COALESCE(t.MaxClinicsOverride, p.MaxClinics) AS EffectiveMaxClinics,
        t.CurrentPeriodEnd,
        DATEDIFF(DAY, SYSUTCDATETIME(), t.CurrentPeriodEnd) AS DaysRemaining,
        CASE
            WHEN t.SubscriptionStatus IN ('SUSPENDED','CANCELLED') THEN CAST(0 AS BIT)
            WHEN t.CurrentPeriodEnd < SYSUTCDATETIME() THEN CAST(0 AS BIT)
            ELSE CAST(1 AS BIT)
        END AS IsAllowed,
        CASE
            WHEN t.SubscriptionStatus = 'SUSPENDED' THEN 'Your clinic workspace has been suspended. Please contact SaaS Admin to reactivate.'
            WHEN t.SubscriptionStatus = 'CANCELLED' THEN 'Your subscription is cancelled. Contact SaaS Admin to renew.'
            WHEN t.CurrentPeriodEnd < SYSUTCDATETIME() THEN 'Your trial or subscription validity has expired. Please renew to continue.'
            ELSE 'OK'
        END AS ReasonMessage
    FROM dbo.Clinics c
    INNER JOIN dbo.Tenants t ON t.ClinicGroupID = c.ClinicGroupID
    INNER JOIN dbo.ClinicGroups cg ON cg.ClinicGroupID = t.ClinicGroupID
    INNER JOIN dbo.SaaSPlans p ON p.PlanID = t.PlanID
    WHERE c.ClinicID = @ClinicID;
END
GO

-- 9. Seed Dedicated SaaSAdmin Role & Separate SaaS Platform Admin Login
IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleName = 'SaaSAdmin')
    INSERT INTO dbo.Roles (RoleName, IsSystemRole, IsStaffRole, Description)
    VALUES ('SaaSAdmin', 1, 1, 'Dedicated SaaS Platform Administrator (creates hospitals, trials, quotas, renewals)');
GO

DECLARE @SaasMenus TABLE (PermissionKey NVARCHAR(100), DisplayName NVARCHAR(120), MenuGroup NVARCHAR(60), SortOrder INT);
INSERT INTO @SaasMenus VALUES
('PLATFORM.SAAS.ADMIN', 'SaaS Super-Admin Console', 'Platform', 200),
('TENANT.BILLING.VIEW', 'My Subscription & Billing', 'Platform', 201);

INSERT INTO dbo.AppMenus (PermissionKey, DisplayName, MenuGroup, SortOrder, IsVisibleInNav)
SELECT m.PermissionKey, m.DisplayName, m.MenuGroup, m.SortOrder, 1
FROM @SaasMenus m
WHERE NOT EXISTS (SELECT 1 FROM dbo.AppMenus a WHERE a.PermissionKey = m.PermissionKey);

-- Grant PLATFORM.SAAS.ADMIN & TENANT.BILLING.VIEW to dedicated SaaSAdmin AND SuperUser
INSERT INTO dbo.RolePermissions (RoleID, MenuID, CanView, CanAdd, CanEdit, CanDelete, CanApprove)
SELECT r.RoleID, m.MenuID, 1, 1, 1, 1, 1
FROM dbo.Roles r
CROSS JOIN dbo.AppMenus m
WHERE r.RoleName IN ('SaaSAdmin','SuperUser')
  AND m.PermissionKey IN ('PLATFORM.SAAS.ADMIN','TENANT.BILLING.VIEW')
  AND NOT EXISTS (SELECT 1 FROM dbo.RolePermissions rp WHERE rp.RoleID = r.RoleID AND rp.MenuID = m.MenuID);

-- ClinicOwner gets TENANT.BILLING.VIEW ONLY (cannot access SaaS Super-Admin Console!)
INSERT INTO dbo.RolePermissions (RoleID, MenuID, CanView, CanAdd, CanEdit, CanDelete, CanApprove)
SELECT r.RoleID, m.MenuID, 1, 1, 1, 0, 0
FROM dbo.Roles r
CROSS JOIN dbo.AppMenus m
WHERE r.RoleName = 'ClinicOwner'
  AND m.PermissionKey = 'TENANT.BILLING.VIEW'
  AND NOT EXISTS (SELECT 1 FROM dbo.RolePermissions rp WHERE rp.RoleID = r.RoleID AND rp.MenuID = m.MenuID);

-- Seed dedicated SaaS Platform Admin account: saasadmin / SaasAdmin@123
DECLARE @SaasRoleID INT = (SELECT TOP 1 RoleID FROM dbo.Roles WHERE RoleName = 'SaaSAdmin');
IF @SaasRoleID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Username = 'saasadmin')
    INSERT INTO dbo.Users
        (Username, PasswordHash, PasswordSalt, FullName, Designation, Email, Phone, RoleID, DefaultClinicID, IsDoctor, IsActive, LandingPageUrl)
    VALUES
        ('saasadmin',
         'bL5tRvLRXNqTfx53yVWozUlS41Yff9itC7K3g6PNm5A=',
         '2iwNn034p+uZOcMgbjhf6w==',
         'Platform SaaS Admin',
         'SaaS Super Administrator',
         'saasadmin@vetscall.in',
         '9800000000',
         @SaasRoleID,
         NULL,
         0,
         1,
         '~/Pages/SaaS/SuperAdminConsole.aspx');
GO
