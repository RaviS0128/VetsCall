using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI.WebControls;
using VetsCall.BAL;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Labs
{
    public partial class PendingLabsQueue : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "LABS.VIEW";
        protected void Page_Load(object sender, EventArgs e) { if (!IsPostBack) Bind(); }
        private void Bind()
        {
            gvLabs.DataSource = SqlHelper.ExecuteDataTable("SELECT LabOrderID, RequisitionId, Status FROM dbo.LabOrders WHERE ClinicID=@C ORDER BY LabOrderID DESC", CommandType.Text, new SqlParameter("@C", CurrentClinicId));
            gvLabs.DataBind();
        }
        protected void gvLabs_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Approve") return;
            new LabReportService().Approve(Convert.ToInt64(gvLabs.DataKeys[Convert.ToInt32(e.CommandArgument)].Value), CurrentUserId);
            Bind();
        }
    }
}