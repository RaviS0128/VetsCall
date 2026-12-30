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
