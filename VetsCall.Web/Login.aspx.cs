using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.Security;
using System.Web.UI;
using VetsCall.BAL;
using VetsCall.DAL;

namespace VetsCall.Web
{
    public partial class Login : Page
    {
        protected void btnLogin_Click(object sender, EventArgs e)
        {
            string tenantCode = txtTenantCode.Text.Trim().ToUpperInvariant();
            string username = txtUsername.Text.Trim();
            string password = txtPassword.Text;

            const string sql = @"
                SELECT u.UserID, u.FullName, u.PasswordHash, u.PasswordSalt, u.RoleID,
                       u.DefaultClinicID, u.ClientID, r.RoleName, r.IsStaffRole,
                       ISNULL(c.ClinicGroupID, 0) AS ClinicGroupID,
                       ISNULL(cg.GroupName, 'Vets Call') AS TenantName,
                       ISNULL(t.TenantID, 0) AS TenantID,
                       ISNULL(t.TenantCode, '') AS TenantCode,
                       ISNULL(t.LogoPath, ISNULL(cg.LogoPath, '')) AS LogoPath
                FROM dbo.Users u
                INNER JOIN dbo.Roles r ON r.RoleID = u.RoleID
                LEFT JOIN dbo.Clinics c ON c.ClinicID = u.DefaultClinicID
                LEFT JOIN dbo.ClinicGroups cg ON cg.ClinicGroupID = c.ClinicGroupID
                LEFT JOIN dbo.Tenants t ON t.ClinicGroupID = c.ClinicGroupID
                WHERE (u.Username = @Username OR u.Email = @Username) AND u.IsActive = 1;";

            DataTable dt = SqlHelper.ExecuteDataTable(sql, CommandType.Text, new SqlParameter("@Username", username));
            if (dt.Rows.Count == 0 || !SecurityHelper.VerifyPassword(password, dt.Rows[0]["PasswordHash"].ToString(), dt.Rows[0]["PasswordSalt"].ToString()))
            {
                litError.Text = "<div class='vc-alert-err'>Invalid Clinic Code, username, or password.</div>";
                return;
            }

            var row = dt.Rows[0];
            int roleId = Convert.ToInt32(row["RoleID"]);
            string dbTenantCode = Convert.ToString(row["TenantCode"]).ToUpperInvariant();
            bool isPlatformAdmin = string.Equals(Convert.ToString(row["RoleName"]), "SaaSAdmin", StringComparison.OrdinalIgnoreCase)
                || SecurityHelper.HasPermission(roleId, "PLATFORM.SAAS.ADMIN", "VIEW");

            // Strict Tenant Isolation: if Clinic Code is provided, verify user belongs to that clinic tenant!
            if (!isPlatformAdmin && !string.IsNullOrEmpty(tenantCode) && !string.Equals(tenantCode, dbTenantCode, StringComparison.OrdinalIgnoreCase))
            {
                litError.Text = "<div class='vc-alert-err'>This username does not belong to Clinic Code '" + Server.HtmlEncode(tenantCode) + "'.</div>";
                return;
            }

            Session.Clear();
            Session["UserID"] = Convert.ToInt32(row["UserID"]);
            Session["FullName"] = row["FullName"].ToString();
            Session["RoleID"] = roleId;
            Session["RoleName"] = Convert.ToString(row["RoleName"]);
            Session["ActiveClinicID"] = row["DefaultClinicID"] == DBNull.Value ? 0 : Convert.ToInt32(row["DefaultClinicID"]);
            Session["ClinicGroupID"] = Convert.ToInt32(row["ClinicGroupID"]);
            Session["TenantID"] = Convert.ToInt32(row["TenantID"]);
            Session["TenantCode"] = dbTenantCode;
            Session["TenantName"] = Convert.ToString(row["TenantName"]);
            Session["TenantLogoUrl"] = Convert.ToString(row["LogoPath"]);
            Session["IsPlatformAdmin"] = isPlatformAdmin;

            FormsAuthentication.SetAuthCookie(username, false);

            if (string.Equals(Convert.ToString(row["RoleName"]), "SaaSAdmin", StringComparison.OrdinalIgnoreCase))
            {
                Response.Redirect("~/Pages/SaaS/SuperAdminConsole.aspx", false);
                return;
            }

            bool isStaff = Convert.ToBoolean(row["IsStaffRole"]);
            if (isStaff)
                Response.Redirect("~/Pages/Home/MessageBoard.aspx", false);
            else
            {
                Session["ClientPortalID"] = row["ClientID"] == DBNull.Value ? 0 : Convert.ToInt32(row["ClientID"]);
                Response.Redirect("~/Portal/MyPets.aspx", false);
            }
        }
    }
}