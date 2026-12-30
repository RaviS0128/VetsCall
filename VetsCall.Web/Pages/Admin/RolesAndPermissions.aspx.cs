using System;
using System.Data;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Admin
{
    public partial class RolesAndPermissions : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "ADMIN.ROLES.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                gvRoles.DataSource = SqlHelper.ExecuteDataTable(@"SELECT r.RoleID, r.RoleName, COUNT(rp.MenuID) AS EnabledMenus
                    FROM dbo.Roles r LEFT JOIN dbo.RolePermissions rp ON rp.RoleID=r.RoleID AND rp.CanView=1 GROUP BY r.RoleID, r.RoleName", CommandType.Text);
                gvRoles.DataBind();
            }
        }
    }
}