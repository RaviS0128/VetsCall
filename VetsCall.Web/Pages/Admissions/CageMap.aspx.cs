using System;
using VetsCall.BAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Admissions
{
    public partial class CageMap : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "IPD.CAGES.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvCages.DataSource = new AdmissionService().GetCageMap(CurrentClinicId); gvCages.DataBind(); }
        }
    }
}