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