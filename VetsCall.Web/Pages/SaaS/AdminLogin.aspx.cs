using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.Security;
using System.Web.UI;
using VetsCall.BAL;
using VetsCall.DAL;

namespace VetsCall.Web.Pages.SaaS
{
    public partial class AdminLogin : Page
    {
        protected void btnAdminLogin_Click(object sender, EventArgs e)
        {
            string username = txtUsername.Text.Trim();
            string password = txtPassword.Text;

            const string sql = @"
                SELECT u.UserID, u.FullName, u.PasswordHash, u.PasswordSalt, u.RoleID, r.RoleName
                FROM dbo.Users u
                INNER JOIN dbo.Roles r ON r.RoleID = u.RoleID
                WHERE u.Username = @Username AND u.IsActive = 1;";

            DataTable dt = SqlHelper.ExecuteDataTable(sql, CommandType.Text, new SqlParameter("@Username", username));
            if (dt.Rows.Count == 0 || !SecurityHelper.VerifyPassword(password, dt.Rows[0]["PasswordHash"].ToString(), dt.Rows[0]["PasswordSalt"].ToString()))
            {
                litError.Text = "<div class='vc-alert-err'>Invalid SaaS Admin username or password.</div>";
                return;
            }

            int roleId = Convert.ToInt32(dt.Rows[0]["RoleID"]);
            if (!SecurityHelper.HasPermission(roleId, "PLATFORM.SAAS.ADMIN", "VIEW"))
            {
                litError.Text = "<div class='vc-alert-err'>Access denied. This portal is only for SaaS Platform Administrators. Clinic users must sign in via Clinic Login.</div>";
                return;
            }

            Session.Clear();
            Session["UserID"] = Convert.ToInt32(dt.Rows[0]["UserID"]);
            Session["FullName"] = dt.Rows[0]["FullName"].ToString();
            Session["RoleID"] = roleId;
            Session["RoleName"] = dt.Rows[0]["RoleName"].ToString();
            Session["ActiveClinicID"] = 0;
            Session["ClinicGroupID"] = 0;
            Session["IsPlatformAdmin"] = true;

            FormsAuthentication.SetAuthCookie(username, false);
            Response.Redirect("~/Pages/SaaS/SuperAdminConsole.aspx", false);
        }
    }
}