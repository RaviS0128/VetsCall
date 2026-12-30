using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Admin
{
    public partial class ConfigureRoles : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "ADMIN.ROLES.EDIT";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                ddlRoles.DataSource = SqlHelper.ExecuteDataTable("SELECT RoleID, RoleName FROM dbo.Roles ORDER BY RoleName", CommandType.Text);
                ddlRoles.DataTextField = "RoleName"; ddlRoles.DataValueField = "RoleID"; ddlRoles.DataBind();
                BindPermissions();
            }
        }

        protected void ddlRoles_Changed(object sender, EventArgs e) => BindPermissions();

        private void BindPermissions()
        {
            int roleId = Convert.ToInt32(ddlRoles.SelectedValue);
            gvPerms.DataSource = SqlHelper.ExecuteDataTable(@"
                SELECT m.MenuID, m.DisplayName,
                       ISNULL(rp.CanView, 0) AS CanView, ISNULL(rp.CanAdd, 0) AS CanAdd, ISNULL(rp.CanEdit, 0) AS CanEdit
                FROM dbo.AppMenus m
                LEFT JOIN dbo.RolePermissions rp ON rp.MenuID = m.MenuID AND rp.RoleID = @R
                ORDER BY m.SortOrder;", CommandType.Text, new SqlParameter("@R", roleId));
            gvPerms.DataBind();
        }

        protected void btnSavePerms_Click(object sender, EventArgs e)
        {
            int roleId = Convert.ToInt32(ddlRoles.SelectedValue);
            foreach (GridViewRow row in gvPerms.Rows)
            {
                int menuId = Convert.ToInt32(gvPerms.DataKeys[row.RowIndex].Value);
                bool cv = ((CheckBox)row.FindControl("chkView")).Checked;
                bool ca = ((CheckBox)row.FindControl("chkAdd")).Checked;
                bool ce = ((CheckBox)row.FindControl("chkEdit")).Checked;

                SqlHelper.ExecuteNonQuery(@"
                    MERGE dbo.RolePermissions AS t USING (SELECT @R AS RoleID, @M AS MenuID) AS s
                    ON t.RoleID=s.RoleID AND t.MenuID=s.MenuID
                    WHEN MATCHED THEN UPDATE SET CanView=@V, CanAdd=@A, CanEdit=@E
                    WHEN NOT MATCHED THEN INSERT (RoleID, MenuID, CanView, CanAdd, CanEdit) VALUES (@R,@M,@V,@A,@E);",
                    CommandType.Text, new SqlParameter("@R", roleId), new SqlParameter("@M", menuId),
                    new SqlParameter("@V", cv), new SqlParameter("@A", ca), new SqlParameter("@E", ce));
            }
            litStatus.Text = "<div class='vc-alert-ok'>Role permissions updated successfully!</div>";
        }
    }
}