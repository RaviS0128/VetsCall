using System;
using VetsCall.BAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Reports
{
    public partial class ReportViewerHost : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "REPORTS.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvReport.DataSource = new ReportingService().GetFinancialSnapshot(CurrentClinicId, DateTime.Today.AddDays(-30), DateTime.Today); gvReport.DataBind(); }
        }
    }
}