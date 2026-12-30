using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Admissions
{
    public partial class InPatientForm : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "IPD.FLOWSHEET.EDIT";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindFlow();
        }

        private void BindFlow()
        {
            gvFlow.DataSource = SqlHelper.ExecuteDataTable(@"
                SELECT FlowEntryID, FlowGroup, TaskLabel,
                       CONCAT(RIGHT('0'+CAST(ScheduledHour AS VARCHAR(2)),2),':',RIGHT('0'+CAST(ScheduledMinute AS VARCHAR(2)),2)) AS TimeSlot,
                       CellStatus
                FROM dbo.InpatientFlowEntries
                WHERE FlowDate = CAST(GETDATE() AS DATE)
                ORDER BY FlowGroup, ScheduledHour, ScheduledMinute;", CommandType.Text);
            gvFlow.DataBind();
        }

        protected void gvFlow_RowCommand(object sender, System.Web.UI.WebControls.GridViewCommandEventArgs e)
        {
            if (e.CommandName != "ToggleCell") return;
            long id = Convert.ToInt64(e.CommandArgument);
            SqlHelper.ExecuteNonQuery(@"
                UPDATE dbo.InpatientFlowEntries
                SET CellStatus = CASE WHEN CellStatus='DUE' THEN 'DONE' ELSE 'DUE' END,
                    RecordedBy = @Uid, RecordedAt = SYSUTCDATETIME()
                WHERE FlowEntryID = @ID;",
                CommandType.Text, new SqlParameter("@Uid", CurrentUserId), new SqlParameter("@ID", id));
            BindFlow();
        }
    }
}