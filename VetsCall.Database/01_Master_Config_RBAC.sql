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