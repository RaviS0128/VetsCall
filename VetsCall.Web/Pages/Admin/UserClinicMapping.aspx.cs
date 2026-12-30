using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Admin
{
    public partial class UserClinicMapping : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "ADMIN.CLINICS.VIEW";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindDropdowns();
                BindMappings();
            }
        }

        private void BindDropdowns()
        {
            ddlUser.DataSource = SqlHelper.ExecuteDataTable(@"
                SELECT u.UserID, u.FullName + ' (' + u.Username + ')' AS DisplayName
                FROM dbo.Users u
                INNER JOIN dbo.Clinics c ON c.ClinicID = u.DefaultClinicID
                WHERE u.IsActive = 1 AND (@IsAdmin = 1 OR @G = 0 OR c.ClinicGroupID = @G)
                ORDER BY u.FullName;",
                CommandType.Text,
                new SqlParameter("@IsAdmin", IsPlatformAdmin ? 1 : 0),
                new SqlParameter("@G", CurrentClinicGroupId));
            ddlUser.DataTextField = "DisplayName";
            ddlUser.DataValueField = "UserID";
            ddlUser.DataBind();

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
        }

        private void BindMappings()
        {
            gvMap.DataSource = SqlHelper.ExecuteDataTable(@"
                SELECT u.Username, u.FullName, r.RoleName, c.ClinicCode, c.ClinicName,
                       CASE WHEN u.DefaultClinicID = c.ClinicID THEN 'Default' ELSE 'Additional' END AS AccessType
                FROM dbo.UserClinicAccess a
                INNER JOIN dbo.Users u ON u.UserID = a.UserID
                INNER JOIN dbo.Roles r ON r.RoleID = u.RoleID
                INNER JOIN dbo.Clinics c ON c.ClinicID = a.ClinicID
                WHERE (@IsAdmin = 1 OR @G = 0 OR c.ClinicGroupID = @G)
                ORDER BY u.FullName, c.ClinicName;",
                CommandType.Text,
                new SqlParameter("@IsAdmin", IsPlatformAdmin ? 1 : 0),
                new SqlParameter("@G", CurrentClinicGroupId));
            gvMap.DataBind();
        }

        protected void btnGrantAccess_Click(object sender, EventArgs e)
        {
            int userId, clinicId;
            if (!int.TryParse(ddlUser.SelectedValue, out userId) || !int.TryParse(ddlBranch.SelectedValue, out clinicId))
            {
                litStatus.Text = "<div class='vc-alert-err'>Select both a staff member and a branch clinic.</div>";
                return;
            }
            SqlHelper.ExecuteNonQuery(@"
                IF NOT EXISTS (SELECT 1 FROM dbo.UserClinicAccess WHERE UserID = @U AND ClinicID = @C)
                    INSERT INTO dbo.UserClinicAccess (UserID, ClinicID) VALUES (@U, @C);",
                CommandType.Text,
                new SqlParameter("@U", userId),
                new SqlParameter("@C", clinicId));
            litStatus.Text = "<div class='vc-alert-ok'>Branch access granted successfully!</div>";
            BindMappings();
        }
    }
}