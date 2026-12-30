using System;
using VetsCall.BAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Compliance
{
    public partial class ReminderTracker : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "COMPLIANCE.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvDue.DataSource = new ComplianceService().GetDueList(CurrentClinicId, DateTime.Today.AddDays(-30), DateTime.Today.AddDays(45)); gvDue.DataBind(); }
        }
    }
}