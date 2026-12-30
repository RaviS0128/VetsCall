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
