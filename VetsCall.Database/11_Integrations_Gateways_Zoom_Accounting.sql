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
