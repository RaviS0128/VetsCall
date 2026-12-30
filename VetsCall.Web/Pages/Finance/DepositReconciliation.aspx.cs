using System;
using VetsCall.BAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Finance
{
    public partial class DepositReconciliation : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "FINANCE.RECON.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvShift.DataSource = new ReconciliationService().GetShiftSummary(CurrentClinicId, DateTime.Today); gvShift.DataBind(); }
        }
    }
}