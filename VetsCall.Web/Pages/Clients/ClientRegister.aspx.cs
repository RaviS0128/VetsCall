using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.BAL;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Clients
{
    public partial class ClientRegister : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "CLIENT.REGISTER.ADD";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                ddlClinic.DataSource = SqlHelper.ExecuteDataTable(@"
                    SELECT ClinicID, ClinicName FROM dbo.Clinics
                    WHERE IsActive = 1 AND (@IsAdmin = 1 OR @G = 0 OR ClinicGroupID = @G)
                    ORDER BY ClinicName;",
                    CommandType.Text,
                    new SqlParameter("@IsAdmin", IsPlatformAdmin ? 1 : 0),
                    new SqlParameter("@G", CurrentClinicGroupId));
                ddlClinic.DataTextField = "ClinicName";
                ddlClinic.DataValueField = "ClinicID";
                ddlClinic.DataBind();
                if (ddlClinic.Items.FindByValue(CurrentClinicId.ToString()) != null)
                    ddlClinic.SelectedValue = CurrentClinicId.ToString();
            }
        }

        protected void btnSaveClient_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtFirstName.Text) || string.IsNullOrWhiteSpace(txtPhone.Text))
            {
                litStatus.Text = "<div class='vc-alert-err'>First Name and Primary Phone are required.</div>";
                return;
            }
            int clinicId;
            if (!int.TryParse(ddlClinic.SelectedValue, out clinicId))
            {
                litStatus.Text = "<div class='vc-alert-err'>Select a valid clinic branch.</div>";
                return;
            }

            string finalEmail = chkGenerateInternal.Checked
                ? $"{txtFirstName.Text.Trim().ToLower()}.{DateTime.UtcNow.Ticks % 10000}@internal.vetscall.in"
                : chkDeclineEmail.Checked ? null : txtEmail.Text.Trim();

            string code = $"CL-{DateTime.UtcNow:yyyyMMdd}-{new Random().Next(100, 999)}";
            const string sql = @"
                INSERT INTO dbo.Clients
                (HomeClinicID, ClientCode, Title, FirstName, LastName, FullNameOtherLang, PhonePrimary, AdditionalPhones,
                 FaxNo, AddressLine1, AddressLine2, City, ZipCode, ClientGSTIN, GuardianName, GuardianEmail, Occupation,
                 Email, ClientDeclinesEmail, GenerateInternalEmail)
                OUTPUT INSERTED.ClientID
                VALUES
                (@Clinic, @Code, @Title, @First, @Last, @Other, @Phone, @AddPhone,
                 @Fax, @A1, @A2, @City, @Zip, @Gst, @Guard, @GuardEmail, @Occ,
                 @Email, @Decline, @AutoEmail);";

            int newClientId = Convert.ToInt32(SqlHelper.ExecuteScalar(sql, CommandType.Text,
                new SqlParameter("@Clinic", clinicId),
                new SqlParameter("@Code", code),
                new SqlParameter("@Title", ddlTitle.SelectedValue),
                new SqlParameter("@First", txtFirstName.Text.Trim()),
                new SqlParameter("@Last", txtLastName.Text.Trim()),
                new SqlParameter("@Other", txtOtherLang.Text.Trim()),
                new SqlParameter("@Phone", txtPhone.Text.Trim()),
                new SqlParameter("@AddPhone", txtAddPhones.Text.Trim()),
                new SqlParameter("@Fax", txtFax.Text.Trim()),
                new SqlParameter("@A1", txtAddr1.Text.Trim()),
                new SqlParameter("@A2", txtAddr2.Text.Trim()),
                new SqlParameter("@City", txtCity.Text.Trim()),
                new SqlParameter("@Zip", txtZip.Text.Trim()),
                new SqlParameter("@Gst", txtGstin.Text.Trim()),
                new SqlParameter("@Guard", txtGuardian.Text.Trim()),
                new SqlParameter("@GuardEmail", txtGuardianEmail.Text.Trim()),
                new SqlParameter("@Occ", txtOccupation.Text.Trim()),
                new SqlParameter("@Email", (object)finalEmail ?? DBNull.Value),
                new SqlParameter("@Decline", chkDeclineEmail.Checked),
                new SqlParameter("@AutoEmail", chkGenerateInternal.Checked)));

            Session["ActiveClientID"] = newClientId;
            litStatus.Text = $"<div class='vc-alert-ok'>Client saved (ID #{newClientId}, Code {code}) and pinned!</div>";
            pnlPortalCred.Visible = false;

            if (chkCreatePortalLogin.Checked)
            {
                object roleObj = SqlHelper.ExecuteScalar("SELECT TOP 1 RoleID FROM dbo.Roles WHERE RoleName = 'Client'", CommandType.Text);
                if (roleObj != null)
                {
                    int clientRoleId = Convert.ToInt32(roleObj);
                    string pUser = !string.IsNullOrWhiteSpace(txtPortalUsername.Text)
                        ? txtPortalUsername.Text.Trim()
                        : (!string.IsNullOrEmpty(finalEmail) ? finalEmail : txtPhone.Text.Trim());
                    object exists = SqlHelper.ExecuteScalar("SELECT COUNT(*) FROM dbo.Users WHERE Username = @U",
                        CommandType.Text, new SqlParameter("@U", pUser));
                    if (Convert.ToInt32(exists) > 0)
                        pUser = code.ToLowerInvariant();

                    string pPwd = string.IsNullOrWhiteSpace(txtPortalPassword.Text)
                        ? SaaSTenantService.GenerateSecurePassword(9)
                        : txtPortalPassword.Text;
                    var hash = SecurityHelper.HashPassword(pPwd);
                    string fullName = (txtFirstName.Text.Trim() + " " + txtLastName.Text.Trim()).Trim();

                    int portalUserId = Convert.ToInt32(SqlHelper.ExecuteScalar(@"
                        INSERT INTO dbo.Users
                            (Username, PasswordHash, PasswordSalt, FullName, Designation, Email, Phone, RoleID, DefaultClinicID, ClientID, IsDoctor, IsActive, LandingPageUrl)
                        OUTPUT INSERTED.UserID
                        VALUES
                            (@U, @H, @S, @Name, 'Pet Owner', @Email, @Phone, @Role, @Clinic, @ClientID, 0, 1, '~/Portal/MyPets.aspx');",
                        CommandType.Text,
                        new SqlParameter("@U", pUser),
                        new SqlParameter("@H", hash.Hash),
                        new SqlParameter("@S", hash.Salt),
                        new SqlParameter("@Name", fullName),
                        new SqlParameter("@Email", string.IsNullOrEmpty(finalEmail) ? pUser + "@portal.local" : finalEmail),
                        new SqlParameter("@Phone", txtPhone.Text.Trim()),
                        new SqlParameter("@Role", clientRoleId),
                        new SqlParameter("@Clinic", clinicId),
                        new SqlParameter("@ClientID", newClientId)));

                    SqlHelper.ExecuteNonQuery(@"
                        IF NOT EXISTS (SELECT 1 FROM dbo.UserClinicAccess WHERE UserID = @U AND ClinicID = @C)
                            INSERT INTO dbo.UserClinicAccess (UserID, ClinicID) VALUES (@U, @C);",
                        CommandType.Text,
                        new SqlParameter("@U", portalUserId),
                        new SqlParameter("@C", clinicId));

                    string tenantCode = Convert.ToString(Session["TenantCode"] ?? "");
                    litPortalCred.Text = "<strong>Pet Owner Portal Login Created!</strong><br />"
                        + "Login URL: <code>/Login.aspx</code> &nbsp;|&nbsp; "
                        + "Clinic Code: <code>" + Server.HtmlEncode(tenantCode) + "</code> &nbsp;|&nbsp; "
                        + "Username: <code>" + Server.HtmlEncode(pUser) + "</code> &nbsp;|&nbsp; "
                        + "Password: <code>" + Server.HtmlEncode(pPwd) + "</code>";
                    pnlPortalCred.Visible = true;
                }
            }
        }
    }
}