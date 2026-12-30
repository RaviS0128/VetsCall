using System;
using System.Data;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Admissions
{
    public partial class InpatientFlowSheet : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "IPD.FLOWSHEET.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvSheet.DataSource = SqlHelper.ExecuteDataTable("SELECT FlowEntryID, AdmissionID, FlowGroup, TaskLabel, ScheduledHour, ScheduledMinute, CellStatus FROM dbo.InpatientFlowEntries WHERE FlowDate=CAST(GETDATE() AS DATE)", CommandType.Text); gvSheet.DataBind(); }
        }
    }
}