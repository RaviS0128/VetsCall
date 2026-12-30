using System;
using System.Data;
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
                gvMap.DataSource = SqlHelper.ExecuteDataTable(@"SELECT u.FullName, c.ClinicName, a.IsDefault
                    FROM dbo.UserClinicAccess a INNER JOIN dbo.Users u ON u.UserID=a.UserID INNER JOIN dbo.Clinics c ON c.ClinicID=a.ClinicID", CommandType.Text);
                gvMap.DataBind();
            }
        }
    }
}