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