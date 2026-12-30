using System;
using VetsCall.BAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Admin
{
    public partial class ClinicParameters : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "ADMIN.CONFIG.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvParams.DataSource = new ConfigService().GetAll(CurrentClinicId); gvParams.DataBind(); }
        }
    }
}