using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.BAL;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Admin
{
    public partial class StaffManagement : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "ADMIN.STAFF.VIEW";
        private readonly SaaSTenantService _saas = new SaaSTenantService();

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindDropdowns();
                BindStaff();
            }
        }

        private void BindDropdowns()
        {
            ddlRole.DataSource = SqlHelper.ExecuteDataTable(
                "SELECT RoleID, RoleName FROM dbo.Roles WHERE RoleName IN ('ClinicOwner','Doctor','Receptionist','Technician','Pharmacist') ORDER BY RoleName",
                CommandType.Text);
            ddlRole.DataTextField = "RoleName";
            ddlRole.DataValueField = "RoleID";
            ddlRole.DataBind();

            ddlBranch.DataSource = SqlHelper.ExecuteDataTable(@"
                SELECT ClinicID, ClinicName FROM dbo.Clinics
                WHERE IsActive = 1 AND (@IsAdmin = 1 OR @G = 0 OR ClinicGroupID = @G)
                ORDER BY ClinicName;",
                CommandType.Text,
                new SqlParameter("@IsAdmin", IsPlatformAdmin ? 1 : 0),
                new SqlParameter("@G", CurrentClinicGroupId));
            ddlBranch.DataTextField = "ClinicName";
            ddlBranch.DataValueField = "ClinicID";
            ddlBranch.DataBind();
            if (ddlBranch.Items.FindByValue(CurrentClinicId.ToString()) != null)
                ddlBranch.SelectedValue = CurrentClinicId.ToString();
        }

        private void BindStaff()
        {
            gvStaff.DataSource = SqlHelper.ExecuteDataTable(@"
                SELECT u.UserID, u.Username, u.FullName, r.RoleName, u.Designation, u.Email, u.Phone,
                       c.ClinicName AS DefaultBranch, u.IsDoctor, u.IsPharmacist, u.IsActive
                FROM dbo.Users u
                INNER JOIN dbo.Roles r ON r.RoleID = u.RoleID
                INNER JOIN dbo.Clinics c ON c.ClinicID = u.DefaultClinicID
                WHERE (@IsAdmin = 1 OR @G = 0 OR c.ClinicGroupID = @G)
                ORDER BY u.UserID DESC;",
                CommandType.Text,
                new SqlParameter("@IsAdmin", IsPlatformAdmin ? 1 : 0),
                new SqlParameter("@G", CurrentClinicGroupId));
            gvStaff.DataBind();
        }

        protected void btnCreateStaff_Click(object sender, EventArgs e)
        {
            string fullName = txtFullName.Text.Trim();
            string email = txtEmail.Text.Trim();
            string username = txtUsername.Text.Trim();
            int roleId, clinicId;

            if (string.IsNullOrEmpty(fullName) || string.IsNullOrEmpty(email) || string.IsNullOrEmpty(username))
            {
                litStatus.Text = "<div class='vc-alert-err'>Full Name, Email, and Username are required.</div>";
                return;
            }
            if (!int.TryParse(ddlRole.SelectedValue, out roleId) || !int.TryParse(ddlBranch.SelectedValue, out clinicId))
            {
                litStatus.Text = "<div class='vc-alert-err'>Select a valid Role and Branch Clinic.</div>";
                return;
            }

            string quotaErr;
            if (!IsPlatformAdmin && !_saas.CheckQuota(clinicId, "USER", out quotaErr))
            {
                litStatus.Text = "<div class='vc-alert-err'>" + Server.HtmlEncode(quotaErr) + "</div>";
                return;
            }

            object exists = SqlHelper.ExecuteScalar("SELECT COUNT(*) FROM dbo.Users WHERE Username = @U",
                CommandType.Text, new SqlParameter("@U", username));
            if (Convert.ToInt32(exists) > 0)
            {
                litStatus.Text = "<div class='vc-alert-err'>Username '" + Server.HtmlEncode(username) + "' is already taken. Choose another username.</div>";
                return;
            }

            string plainPwd = string.IsNullOrWhiteSpace(txtPassword.Text)
                ? SaaSTenantService.GenerateSecurePassword(10)
                : txtPassword.Text;
            var hash = SecurityHelper.HashPassword(plainPwd);

            string roleName = ddlRole.SelectedItem.Text;
            bool isDoc = chkIsDoctor.Checked || roleName == "Doctor";
            bool isPh = chkIsPharmacist.Checked || roleName == "Pharmacist";

            int newUserId = Convert.ToInt32(SqlHelper.ExecuteScalar(@"
                INSERT INTO dbo.Users
                    (Username, PasswordHash, PasswordSalt, FullName, Designation, LicenseNumber, Email, Phone,
                     RoleID, DefaultClinicID, IsDoctor, IsPharmacist, IsActive)
                OUTPUT INSERTED.UserID
                VALUES
                    (@U, @H, @S, @Name, @Desig, @Lic, @Email, @Phone, @Role, @Clinic, @IsDoc, @IsPh, 1);",
                CommandType.Text,
                new SqlParameter("@U", username),
                new SqlParameter("@H", hash.Hash),
                new SqlParameter("@S", hash.Salt),
                new SqlParameter("@Name", fullName),
                new SqlParameter("@Desig", string.IsNullOrWhiteSpace(txtDesignation.Text) ? roleName : txtDesignation.Text.Trim()),
                new SqlParameter("@Lic", string.IsNullOrWhiteSpace(txtLicense.Text) ? (object)DBNull.Value : txtLicense.Text.Trim()),
                new SqlParameter("@Email", email),
                new SqlParameter("@Phone", string.IsNullOrWhiteSpace(txtPhone.Text) ? (object)DBNull.Value : txtPhone.Text.Trim()),
                new SqlParameter("@Role", roleId),
                new SqlParameter("@Clinic", clinicId),
                new SqlParameter("@IsDoc", isDoc),
                new SqlParameter("@IsPh", isPh)));

            SqlHelper.ExecuteNonQuery(@"
                IF NOT EXISTS (SELECT 1 FROM dbo.UserClinicAccess WHERE UserID = @U AND ClinicID = @C)
                    INSERT INTO dbo.UserClinicAccess (UserID, ClinicID) VALUES (@U, @C);",
                CommandType.Text,
                new SqlParameter("@U", newUserId),
                new SqlParameter("@C", clinicId));

            string tenantCode = Convert.ToString(Session["TenantCode"] ?? "");
            litCredClinicCode.Text = Server.HtmlEncode(string.IsNullOrEmpty(tenantCode) ? "(Default)" : tenantCode);
            litCredRole.Text = Server.HtmlEncode(roleName);
            litCredUser.Text = Server.HtmlEncode(username);
            litCredPass.Text = Server.HtmlEncode(plainPwd);
            pnlStaffCred.Visible = true;
            litStatus.Text = "<div class='vc-alert-ok'>Staff account created for " + Server.HtmlEncode(fullName) + ".</div>";

            txtFullName.Text = string.Empty;
            txtUsername.Text = string.Empty;
            txtEmail.Text = string.Empty;
            txtPhone.Text = string.Empty;
            BindStaff();
        }
    }
}