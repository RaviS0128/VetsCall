using System;
using System.Data;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Admin
{
    public partial class StaffManagement : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "ADMIN.STAFF.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                gvStaff.DataSource = SqlHelper.ExecuteDataTable("SELECT u.UserID, u.FullName, u.Email, r.RoleName, u.IsActive FROM dbo.Users u LEFT JOIN dbo.Roles r ON r.RoleID=u.PrimaryRoleID", CommandType.Text);
                gvStaff.DataBind();
            }
        }
    }
}