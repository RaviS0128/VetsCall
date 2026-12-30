using System;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Security.Cryptography;
using System.Text.RegularExpressions;
using System.Web;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class TenantProvisionRequest
    {
        public string ClinicName { get; set; }
        public string SubdomainSlug { get; set; }
        public string AddressLine1 { get; set; }
        public string City { get; set; }
        public string StateName { get; set; }
        public string StateCode { get; set; }
        public string ZipCode { get; set; }
        public string Website { get; set; }
        public string LogoPath { get; set; }
        public string OwnerName { get; set; }
        public string OwnerEmail { get; set; }
        public string OwnerPhone { get; set; }
        public string CompanyGSTIN { get; set; }
        public string DrugLicenseNo { get; set; }
        public int PlanId { get; set; }
        public string BillingCycle { get; set; }
        public string RegistrationSource { get; set; } // "ADMIN" or "SELF_TRIAL"
        public string SubscriptionStatus { get; set; } // "ACTIVE" or "TRIAL"
        public int ValidityDays { get; set; }
        public int? MaxUsersOverride { get; set; }
        public int? MaxClinicsOverride { get; set; }
        public int? CreatedByAdminUserId { get; set; }
        public string AdminUsername { get; set; }
        public string PlainPassword { get; set; }
    }

    public class TenantProvisionResult
    {
        public bool Success { get; set; }
        public int TenantId { get; set; }
        public int ClinicId { get; set; }
        public string TenantCode { get; set; }
        public string AdminUsername { get; set; }
        public string GeneratedPassword { get; set; }
        public string LogoPath { get; set; }
        public DateTime ValidUntil { get; set; }
        public string RegistrationSource { get; set; }
        public string Message { get; set; }
    }

    public class SaaSTenantService
    {
        public static string GenerateSecurePassword(int length = 10)
        {
            const string upper = "ABCDEFGHJKLMNPQRSTUVWXYZ";
            const string lower = "abcdefghijkmnopqrstuvwxyz";
            const string digits = "23456789";
            const string special = "@#$%";
            string all = upper + lower + digits + special;

            if (length < 8) length = 8;
            byte[] data = new byte[length];
            using (var rng = RandomNumberGenerator.Create())
            {
                rng.GetBytes(data);
            }

            char[] chars = new char[length];
            chars[0] = upper[data[0] % upper.Length];
            chars[1] = lower[data[1] % lower.Length];
            chars[2] = digits[data[2] % digits.Length];
            chars[3] = special[data[3] % special.Length];
            for (int i = 4; i < length; i++)
                chars[i] = all[data[i] % all.Length];

            return new string(chars);
        }

        public static string BuildSafeSlug(string clinicName)
        {
            string cleaned = Regex.Replace((clinicName ?? "clinic").ToLowerInvariant(), @"[^a-z0-9]+", "-").Trim('-');
            if (string.IsNullOrEmpty(cleaned)) cleaned = "clinic";
            if (cleaned.Length > 32) cleaned = cleaned.Substring(0, 32).Trim('-');
            return cleaned;
        }

        public static string GenerateUniqueUsername(string clinicName)
        {
            string baseName = Regex.Replace((clinicName ?? "clinic").ToLowerInvariant(), @"[^a-z0-9]+", "");
            if (string.IsNullOrEmpty(baseName)) baseName = "clinic";
            if (baseName.Length > 14) baseName = baseName.Substring(0, 14);
            string candidate = baseName + "_admin";

            object exists = SqlHelper.ExecuteScalar(
                "SELECT COUNT(*) FROM dbo.Users WHERE Username = @U",
                CommandType.Text, new SqlParameter("@U", candidate));
            if (Convert.ToInt32(exists) == 0) return candidate;

            byte[] b = new byte[2];
            using (var rng = RandomNumberGenerator.Create()) rng.GetBytes(b);
            int suffix = 100 + ((b[0] * 256 + b[1]) % 899);
            return baseName + "_" + suffix;
        }

        public string SaveUploadedLogo(HttpPostedFile file, HttpServerUtility server, out string errorMsg)
        {
            errorMsg = string.Empty;
            if (file == null || file.ContentLength == 0) return null;

            string ext = (Path.GetExtension(file.FileName) ?? string.Empty).ToLowerInvariant();
            if (ext != ".png" && ext != ".jpg" && ext != ".jpeg" && ext != ".webp")
            {
                errorMsg = "Only PNG, JPG, JPEG, or WEBP logo files are allowed.";
                return null;
            }
            if (file.ContentLength > 2 * 1024 * 1024)
            {
                errorMsg = "Logo file size must be 2 MB or less.";
                return null;
            }

            string folderRel = "~/Uploads/Logos/";
            string folderAbs = server.MapPath(folderRel);
            if (!Directory.Exists(folderAbs)) Directory.CreateDirectory(folderAbs);

            string fileName = "logo_" + Guid.NewGuid().ToString("N") + ext;
            file.SaveAs(Path.Combine(folderAbs, fileName));
            return folderRel + fileName;
        }

        public DataTable GetPlans()
        {
            return SqlHelper.ExecuteDataTable(
                "SELECT PlanID, PlanCode, PlanName, MonthlyPriceInr, YearlyPriceInr, MaxClinics, MaxUsers, MaxPatients, MonthlyMsgQuota, HasZoomVideo, HasAccountingSync, HasCentralWarehouse, HasIpdWard FROM dbo.SaaSPlans WHERE IsActive = 1 ORDER BY MonthlyPriceInr ASC",
                CommandType.Text);
        }

        public DataTable GetDashboardKpis()
        {
            const string sql = @"
                SELECT
                    COUNT(*) AS TotalTenants,
                    SUM(CASE WHEN SubscriptionStatus = 'ACTIVE' AND CurrentPeriodEnd >= SYSUTCDATETIME() THEN 1 ELSE 0 END) AS ActivePaid,
                    SUM(CASE WHEN SubscriptionStatus = 'TRIAL' AND CurrentPeriodEnd >= SYSUTCDATETIME() THEN 1 ELSE 0 END) AS ActiveTrials,
                    SUM(CASE WHEN RegistrationSource = 'SELF_TRIAL' THEN 1 ELSE 0 END) AS SelfTrialCount,
                    SUM(CASE WHEN SubscriptionStatus = 'SUSPENDED' OR CurrentPeriodEnd < SYSUTCDATETIME() THEN 1 ELSE 0 END) AS BlockedOrExpired,
                    SUM(CASE WHEN CurrentPeriodEnd >= SYSUTCDATETIME() AND CurrentPeriodEnd <= DATEADD(DAY, 7, SYSUTCDATETIME()) THEN 1 ELSE 0 END) AS ExpiringSoon
                FROM dbo.Tenants;";
            return SqlHelper.ExecuteDataTable(sql, CommandType.Text);
        }

        public DataTable GetAllTenants(string sourceFilter = "")
        {
            const string sql = @"
                SELECT t.TenantID,
                       t.TenantCode,
                       t.LogoPath,
                       cg.GroupName AS ClinicGroupName,
                       t.SubdomainSlug,
                       t.RegistrationSource,
                       p.PlanName,
                       t.SubscriptionStatus,
                       t.BillingCycle,
                       t.OwnerName,
                       t.OwnerEmail,
                       t.OwnerPhone,
                       t.City,
                       t.CompanyGSTIN,
                       t.InitialAdminUsername,
                       t.CurrentPeriodEnd AS ValidUntil,
                       (SELECT COUNT(*) FROM dbo.Clinics c WHERE c.ClinicGroupID = t.ClinicGroupID AND c.IsActive = 1) AS ActiveClinics,
                       COALESCE(t.MaxClinicsOverride, p.MaxClinics) AS MaxClinics,
                       (SELECT COUNT(*) FROM dbo.Users u INNER JOIN dbo.Clinics c ON c.ClinicID = u.DefaultClinicID WHERE c.ClinicGroupID = t.ClinicGroupID AND u.IsActive = 1) AS ActiveUsers,
                       COALESCE(t.MaxUsersOverride, p.MaxUsers) AS MaxUsers
                FROM dbo.Tenants t
                INNER JOIN dbo.ClinicGroups cg ON cg.ClinicGroupID = t.ClinicGroupID
                INNER JOIN dbo.SaaSPlans p ON p.PlanID = t.PlanID
                WHERE (@Filter = ''
                       OR (@Filter = 'ADMIN' AND t.RegistrationSource = 'ADMIN')
                       OR (@Filter = 'SELF_TRIAL' AND t.RegistrationSource = 'SELF_TRIAL')
                       OR (@Filter = 'SUSPENDED' AND t.SubscriptionStatus = 'SUSPENDED')
                       OR (@Filter = 'EXPIRED' AND t.CurrentPeriodEnd < SYSUTCDATETIME()))
                ORDER BY t.CreatedAt DESC;";
            return SqlHelper.ExecuteDataTable(sql, CommandType.Text,
                new SqlParameter("@Filter", sourceFilter ?? string.Empty));
        }

        public DataTable GetTenantByClinicId(int clinicId)
        {
            const string sql = @"
                SELECT TOP 1
                       t.TenantID, t.ClinicGroupID, t.TenantCode, cg.GroupName, t.SubdomainSlug,
                       t.LogoPath, t.RegistrationSource, t.OwnerName, t.OwnerEmail, t.OwnerPhone,
                       t.AddressLine1, t.City, t.StateName, t.StateCode, t.ZipCode, t.Website,
                       t.CompanyGSTIN, t.DrugLicenseNo, t.InitialAdminUsername,
                       t.PlanID, p.PlanCode, p.PlanName,
                       t.SubscriptionStatus, t.BillingCycle, t.TrialEndsAt, t.CurrentPeriodStart, t.CurrentPeriodEnd,
                       p.MonthlyPriceInr, p.YearlyPriceInr,
                       COALESCE(t.MaxClinicsOverride, p.MaxClinics) AS MaxClinics,
                       COALESCE(t.MaxUsersOverride, p.MaxUsers) AS MaxUsers,
                       p.MaxPatients, p.MonthlyMsgQuota,
                       p.HasZoomVideo, p.HasAccountingSync, p.HasCentralWarehouse, p.HasIpdWard,
                       (SELECT COUNT(*) FROM dbo.Clinics c WHERE c.ClinicGroupID = t.ClinicGroupID AND c.IsActive = 1) AS UsedClinics,
                       (SELECT COUNT(*) FROM dbo.Users u INNER JOIN dbo.Clinics c ON c.ClinicID = u.DefaultClinicID WHERE c.ClinicGroupID = t.ClinicGroupID AND u.IsActive = 1) AS UsedUsers,
                       (SELECT COUNT(*) FROM dbo.Patients pt INNER JOIN dbo.Clinics c ON c.ClinicID = pt.HomeClinicID WHERE c.ClinicGroupID = t.ClinicGroupID AND pt.IsActive = 1) AS UsedPatients
                FROM dbo.Clinics cl
                INNER JOIN dbo.Tenants t ON t.ClinicGroupID = cl.ClinicGroupID
                INNER JOIN dbo.ClinicGroups cg ON cg.ClinicGroupID = t.ClinicGroupID
                INNER JOIN dbo.SaaSPlans p ON p.PlanID = t.PlanID
                WHERE cl.ClinicID = @C;";
            return SqlHelper.ExecuteDataTable(sql, CommandType.Text, new SqlParameter("@C", clinicId));
        }

        public bool ValidateTenantAccess(int clinicId, out string reasonMessage)
        {
            reasonMessage = string.Empty;
            try
            {
                DataTable dt = SqlHelper.ExecuteDataTable("dbo.usp_CheckTenantAccess",
                    CommandType.StoredProcedure, new SqlParameter("@ClinicID", clinicId));
                if (dt.Rows.Count == 0) return true;
                bool allowed = Convert.ToBoolean(dt.Rows[0]["IsAllowed"]);
                reasonMessage = Convert.ToString(dt.Rows[0]["ReasonMessage"]);
                return allowed;
            }
            catch
            {
                return true;
            }
        }

        public TenantProvisionResult ProvisionNewTenant(TenantProvisionRequest req)
        {
            if (req == null || string.IsNullOrWhiteSpace(req.ClinicName) || string.IsNullOrWhiteSpace(req.OwnerName) || string.IsNullOrWhiteSpace(req.OwnerEmail))
            {
                return new TenantProvisionResult { Success = false, Message = "Clinic name, contact person, and email are required." };
            }

            string slug = string.IsNullOrWhiteSpace(req.SubdomainSlug)
                ? BuildSafeSlug(req.ClinicName) + "-" + DateTime.UtcNow.ToString("MMddHHmm")
                : BuildSafeSlug(req.SubdomainSlug);

            string username = string.IsNullOrWhiteSpace(req.AdminUsername)
                ? GenerateUniqueUsername(req.ClinicName)
                : req.AdminUsername.Trim();

            string plainPassword = string.IsNullOrWhiteSpace(req.PlainPassword)
                ? GenerateSecurePassword(10)
                : req.PlainPassword;

            int validityDays = req.ValidityDays > 0 ? req.ValidityDays : 14;
            string source = req.RegistrationSource == "ADMIN" ? "ADMIN" : "SELF_TRIAL";
            string status = req.SubscriptionStatus == "ACTIVE" ? "ACTIVE" : "TRIAL";

            try
            {
                var creds = SecurityHelper.HashPassword(plainPassword);
                var outTenantId = new SqlParameter("@OutTenantID", SqlDbType.Int) { Direction = ParameterDirection.Output };
                var outClinicId = new SqlParameter("@OutClinicID", SqlDbType.Int) { Direction = ParameterDirection.Output };
                var outTenantCode = new SqlParameter("@OutTenantCode", SqlDbType.NVarChar, 30) { Direction = ParameterDirection.Output };

                SqlHelper.ExecuteNonQuery("dbo.usp_ProvisionNewTenant", CommandType.StoredProcedure,
                    new SqlParameter("@ClinicName", req.ClinicName.Trim()),
                    new SqlParameter("@SubdomainSlug", slug),
                    new SqlParameter("@AddressLine1", string.IsNullOrWhiteSpace(req.AddressLine1) ? (object)DBNull.Value : req.AddressLine1.Trim()),
                    new SqlParameter("@City", string.IsNullOrWhiteSpace(req.City) ? (object)DBNull.Value : req.City.Trim()),
                    new SqlParameter("@StateName", string.IsNullOrWhiteSpace(req.StateName) ? (object)DBNull.Value : req.StateName.Trim()),
                    new SqlParameter("@StateCode", string.IsNullOrWhiteSpace(req.StateCode) ? "27" : req.StateCode.Trim()),
                    new SqlParameter("@ZipCode", string.IsNullOrWhiteSpace(req.ZipCode) ? (object)DBNull.Value : req.ZipCode.Trim()),
                    new SqlParameter("@Website", string.IsNullOrWhiteSpace(req.Website) ? (object)DBNull.Value : req.Website.Trim()),
                    new SqlParameter("@LogoPath", string.IsNullOrWhiteSpace(req.LogoPath) ? (object)DBNull.Value : req.LogoPath.Trim()),
                    new SqlParameter("@OwnerName", req.OwnerName.Trim()),
                    new SqlParameter("@OwnerEmail", req.OwnerEmail.Trim()),
                    new SqlParameter("@OwnerPhone", string.IsNullOrWhiteSpace(req.OwnerPhone) ? (object)DBNull.Value : req.OwnerPhone.Trim()),
                    new SqlParameter("@CompanyGSTIN", string.IsNullOrWhiteSpace(req.CompanyGSTIN) ? (object)DBNull.Value : req.CompanyGSTIN.Trim().ToUpperInvariant()),
                    new SqlParameter("@DrugLicenseNo", string.IsNullOrWhiteSpace(req.DrugLicenseNo) ? (object)DBNull.Value : req.DrugLicenseNo.Trim().ToUpperInvariant()),
                    new SqlParameter("@PlanID", req.PlanId),
                    new SqlParameter("@BillingCycle", req.BillingCycle == "YEARLY" ? "YEARLY" : "MONTHLY"),
                    new SqlParameter("@RegistrationSource", source),
                    new SqlParameter("@SubscriptionStatus", status),
                    new SqlParameter("@ValidityDays", validityDays),
                    new SqlParameter("@MaxUsersOverride", req.MaxUsersOverride.HasValue && req.MaxUsersOverride.Value > 0 ? (object)req.MaxUsersOverride.Value : DBNull.Value),
                    new SqlParameter("@MaxClinicsOverride", req.MaxClinicsOverride.HasValue && req.MaxClinicsOverride.Value > 0 ? (object)req.MaxClinicsOverride.Value : DBNull.Value),
                    new SqlParameter("@CreatedByAdminUserID", req.CreatedByAdminUserId.HasValue ? (object)req.CreatedByAdminUserId.Value : DBNull.Value),
                    new SqlParameter("@MustChangePassword", source == "ADMIN" ? 1 : 0),
                    new SqlParameter("@AdminUsername", username),
                    new SqlParameter("@PasswordHash", creds.Hash),
                    new SqlParameter("@PasswordSalt", creds.Salt),
                    outTenantId, outClinicId, outTenantCode);

                return new TenantProvisionResult
                {
                    Success = true,
                    TenantId = Convert.ToInt32(outTenantId.Value),
                    ClinicId = Convert.ToInt32(outClinicId.Value),
                    TenantCode = Convert.ToString(outTenantCode.Value),
                    AdminUsername = username,
                    GeneratedPassword = plainPassword,
                    LogoPath = req.LogoPath,
                    ValidUntil = DateTime.UtcNow.AddDays(validityDays),
                    RegistrationSource = source,
                    Message = source == "ADMIN"
                        ? "Hospital/Clinic registered successfully with unique code and login credentials."
                        : "14-Day Free Trial workspace created! Save your Unique Clinic Code and login credentials below."
                };
            }
            catch (Exception ex)
            {
                return new TenantProvisionResult { Success = false, Message = ex.Message };
            }
        }

        public bool CheckQuota(int clinicId, string resourceType, out string message)
        {
            message = string.Empty;
            DataTable dt = GetTenantByClinicId(clinicId);
            if (dt.Rows.Count == 0) return true;
            DataRow r = dt.Rows[0];

            if (resourceType == "CLINIC" && Convert.ToInt32(r["UsedClinics"]) >= Convert.ToInt32(r["MaxClinics"]))
            {
                message = "Branch clinic limit reached (" + r["MaxClinics"] + "). Contact SaaS Admin to upgrade.";
                return false;
            }
            if (resourceType == "USER" && Convert.ToInt32(r["UsedUsers"]) >= Convert.ToInt32(r["MaxUsers"]))
            {
                message = "User account limit reached (" + r["MaxUsers"] + "). Contact SaaS Admin to upgrade.";
                return false;
            }
            if (resourceType == "PATIENT" && Convert.ToInt32(r["UsedPatients"]) >= Convert.ToInt32(r["MaxPatients"]))
            {
                message = "Patient record limit reached (" + r["MaxPatients"] + "). Contact SaaS Admin to upgrade.";
                return false;
            }
            return true;
        }

        public string AddBranchForTenant(int clinicGroupId, int ownerUserId, string branchName, string addressLine1,
            string city, string stateName, string stateCode, string zipCode, string phone, string email, string gstin, string drugLicenseNo,
            out int newClinicId)
        {
            newClinicId = 0;
            if (string.IsNullOrWhiteSpace(branchName)) return "Branch name is required.";
            try
            {
                var outClinic = new SqlParameter("@OutClinicID", SqlDbType.Int) { Direction = ParameterDirection.Output };
                SqlHelper.ExecuteNonQuery("dbo.usp_AddTenantBranch", CommandType.StoredProcedure,
                    new SqlParameter("@ClinicGroupID", clinicGroupId),
                    new SqlParameter("@OwnerUserID", ownerUserId),
                    new SqlParameter("@BranchName", branchName.Trim()),
                    new SqlParameter("@AddressLine1", string.IsNullOrWhiteSpace(addressLine1) ? (object)DBNull.Value : addressLine1.Trim()),
                    new SqlParameter("@City", string.IsNullOrWhiteSpace(city) ? (object)DBNull.Value : city.Trim()),
                    new SqlParameter("@StateName", string.IsNullOrWhiteSpace(stateName) ? (object)DBNull.Value : stateName.Trim()),
                    new SqlParameter("@StateCode", string.IsNullOrWhiteSpace(stateCode) ? "27" : stateCode.Trim()),
                    new SqlParameter("@ZipCode", string.IsNullOrWhiteSpace(zipCode) ? (object)DBNull.Value : zipCode.Trim()),
                    new SqlParameter("@Phone", string.IsNullOrWhiteSpace(phone) ? (object)DBNull.Value : phone.Trim()),
                    new SqlParameter("@Email", string.IsNullOrWhiteSpace(email) ? (object)DBNull.Value : email.Trim()),
                    new SqlParameter("@GSTIN", string.IsNullOrWhiteSpace(gstin) ? (object)DBNull.Value : gstin.Trim().ToUpperInvariant()),
                    new SqlParameter("@DrugLicenseNo", string.IsNullOrWhiteSpace(drugLicenseNo) ? (object)DBNull.Value : drugLicenseNo.Trim().ToUpperInvariant()),
                    outClinic);
                newClinicId = Convert.ToInt32(outClinic.Value);
                return string.Empty;
            }
            catch (Exception ex)
            {
                return ex.Message;
            }
        }

        public DataTable GetTenantBranches(int clinicGroupId)
        {
            const string sql = @"
                SELECT ClinicID, ClinicCode, ClinicName, City, StateName, Phone, Email, GSTIN, DrugLicenseNo, IsActive
                FROM dbo.Clinics
                WHERE ClinicGroupID = @G
                ORDER BY ClinicID ASC;";
            return SqlHelper.ExecuteDataTable(sql, CommandType.Text, new SqlParameter("@G", clinicGroupId));
        }

        public DataTable GetTenantUsers(int clinicGroupId)
        {
            const string sql = @"
                SELECT u.UserID, u.Username, u.FullName, r.RoleName, u.Email, u.Phone, c.ClinicName AS DefaultBranch, u.IsActive
                FROM dbo.Users u
                INNER JOIN dbo.Roles r ON r.RoleID = u.RoleID
                INNER JOIN dbo.Clinics c ON c.ClinicID = u.DefaultClinicID
                WHERE c.ClinicGroupID = @G
                ORDER BY u.CreatedAt DESC;";
            return SqlHelper.ExecuteDataTable(sql, CommandType.Text, new SqlParameter("@G", clinicGroupId));
        }

        public void SetTenantStatus(int tenantId, string status)
        {
            SqlHelper.ExecuteNonQuery(
                "UPDATE dbo.Tenants SET SubscriptionStatus = @S, UpdatedAt = SYSUTCDATETIME() WHERE TenantID = @ID",
                CommandType.Text,
                new SqlParameter("@S", status),
                new SqlParameter("@ID", tenantId));
        }

        public bool ResetTenantOwnerPassword(int tenantId, out string tenantCode, out string username, out string newPassword)
        {
            tenantCode = string.Empty;
            username = string.Empty;
            newPassword = string.Empty;

            DataTable dt = SqlHelper.ExecuteDataTable(@"
                SELECT TOP 1 t.TenantCode, u.UserID, u.Username
                FROM dbo.Tenants t
                INNER JOIN dbo.Clinics c ON c.ClinicGroupID = t.ClinicGroupID
                INNER JOIN dbo.Users u ON u.DefaultClinicID = c.ClinicID
                INNER JOIN dbo.Roles r ON r.RoleID = u.RoleID
                WHERE t.TenantID = @T AND (u.Username = t.InitialAdminUsername OR r.RoleName = 'ClinicOwner')
                ORDER BY CASE WHEN u.Username = t.InitialAdminUsername THEN 0 ELSE 1 END, u.UserID ASC;",
                CommandType.Text, new SqlParameter("@T", tenantId));

            if (dt.Rows.Count == 0) return false;
            int userId = Convert.ToInt32(dt.Rows[0]["UserID"]);
            tenantCode = Convert.ToString(dt.Rows[0]["TenantCode"]);
            username = Convert.ToString(dt.Rows[0]["Username"]);
            newPassword = GenerateSecurePassword(10);

            var creds = SecurityHelper.HashPassword(newPassword);
            SqlHelper.ExecuteNonQuery(
                "UPDATE dbo.Users SET PasswordHash = @H, PasswordSalt = @S WHERE UserID = @ID",
                CommandType.Text,
                new SqlParameter("@H", creds.Hash),
                new SqlParameter("@S", creds.Salt),
                new SqlParameter("@ID", userId));
            return true;
        }

        public void RenewOrExtendTenant(int tenantId, int planId, int addDays, int? maxUsersOverride, int? maxClinicsOverride, string paymentRef, int adminUserId)
        {
            DataTable dtPlan = SqlHelper.ExecuteDataTable(
                "SELECT MonthlyPriceInr, YearlyPriceInr FROM dbo.SaaSPlans WHERE PlanID = @P",
                CommandType.Text, new SqlParameter("@P", planId));
            decimal subtotal = 0;
            if (dtPlan.Rows.Count > 0)
            {
                subtotal = addDays >= 360
                    ? Convert.ToDecimal(dtPlan.Rows[0]["YearlyPriceInr"])
                    : Convert.ToDecimal(dtPlan.Rows[0]["MonthlyPriceInr"]);
            }
            decimal gst = Math.Round(subtotal * 0.18m, 2);
            decimal total = subtotal + gst;
            string cycle = addDays >= 360 ? "YEARLY" : "MONTHLY";
            string invNo = "SAAS/" + DateTime.UtcNow.ToString("yyyyMMddHHmmss") + "/" + tenantId;

            SqlHelper.ExecuteNonQuery(@"
                UPDATE dbo.Tenants
                SET PlanID = @PlanID,
                    BillingCycle = @Cycle,
                    SubscriptionStatus = 'ACTIVE',
                    MaxUsersOverride = CASE WHEN @MaxU IS NULL THEN MaxUsersOverride ELSE @MaxU END,
                    MaxClinicsOverride = CASE WHEN @MaxC IS NULL THEN MaxClinicsOverride ELSE @MaxC END,
                    CurrentPeriodEnd = DATEADD(DAY, @Days, CASE WHEN CurrentPeriodEnd > SYSUTCDATETIME() THEN CurrentPeriodEnd ELSE SYSUTCDATETIME() END),
                    UpdatedAt = SYSUTCDATETIME()
                WHERE TenantID = @TenantID;

                INSERT INTO dbo.TenantInvoices
                    (InvoiceNumber, TenantID, PlanID, BillingCycle, PeriodStart, PeriodEnd, SubtotalAmount, GstAmount, TotalAmount, PaymentStatus, PaymentRef, PaidAt, CreatedBy)
                VALUES
                    (@InvNo, @TenantID, @PlanID, @Cycle, CAST(GETUTCDATE() AS DATE), DATEADD(DAY, @Days, CAST(GETUTCDATE() AS DATE)),
                     @Sub, @Gst, @Tot, 'PAID', @Ref, SYSUTCDATETIME(), @By);",
                CommandType.Text,
                new SqlParameter("@PlanID", planId),
                new SqlParameter("@Cycle", cycle),
                new SqlParameter("@Days", addDays),
                new SqlParameter("@MaxU", maxUsersOverride.HasValue && maxUsersOverride.Value > 0 ? (object)maxUsersOverride.Value : DBNull.Value),
                new SqlParameter("@MaxC", maxClinicsOverride.HasValue && maxClinicsOverride.Value > 0 ? (object)maxClinicsOverride.Value : DBNull.Value),
                new SqlParameter("@TenantID", tenantId),
                new SqlParameter("@InvNo", invNo),
                new SqlParameter("@Sub", subtotal),
                new SqlParameter("@Gst", gst),
                new SqlParameter("@Tot", total),
                new SqlParameter("@Ref", string.IsNullOrWhiteSpace(paymentRef) ? "MANUAL-ADMIN" : paymentRef.Trim()),
                new SqlParameter("@By", adminUserId));
        }

        public DataTable GetTenantInvoices(int tenantId)
        {
            const string sql = @"
                SELECT ti.InvoiceNumber, p.PlanName, ti.BillingCycle, ti.PeriodStart, ti.PeriodEnd,
                       ti.SubtotalAmount, ti.GstAmount, ti.TotalAmount, ti.PaymentStatus, ti.PaymentRef, ti.PaidAt
                FROM dbo.TenantInvoices ti
                INNER JOIN dbo.SaaSPlans p ON p.PlanID = ti.PlanID
                WHERE ti.TenantID = @T
                ORDER BY ti.CreatedAt DESC;";
            return SqlHelper.ExecuteDataTable(sql, CommandType.Text, new SqlParameter("@T", tenantId));
        }
    }
}