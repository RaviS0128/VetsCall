using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Home
{
    public partial class MessageBoard : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "HOME.MESSAGEBOARD.VIEW";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) LoadBoard();
        }

        private void LoadBoard()
        {
            litApptReqs.Text = Convert.ToString(SqlHelper.ExecuteScalar(
                "SELECT COUNT(*) FROM dbo.Appointments WHERE ClinicID=@C AND Status='PORTAL_REQ'",
                CommandType.Text, new SqlParameter("@C", CurrentClinicId)));

            litRefillReqs.Text = "0"; // Bind to dbo.PortalRequests WHERE RequestType='REFILL'

            rptMessages.DataSource = SqlHelper.ExecuteDataTable(@"
                SELECT TOP 40 SenderName, Scope, BodyText, ActionRequired, CreatedAt
                FROM dbo.MessageBoardEntries
                WHERE ClinicID = @C AND Scope IN ('PUBLIC','PRIVATE') AND IsHidden = 0
                ORDER BY CreatedAt DESC;", CommandType.Text, new SqlParameter("@C", CurrentClinicId));
            rptMessages.DataBind();

            rptPortalMessages.DataSource = SqlHelper.ExecuteDataTable(@"
                SELECT TOP 20 SenderName, BodyText, CreatedAt
                FROM dbo.MessageBoardEntries
                WHERE ClinicID = @C AND Scope = 'PORTAL' AND IsHidden = 0
                ORDER BY CreatedAt DESC;", CommandType.Text, new SqlParameter("@C", CurrentClinicId));
            rptPortalMessages.DataBind();
        }

        protected void btnPost_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtNewMessage.Text)) return;
            SqlHelper.ExecuteNonQuery(@"
                INSERT INTO dbo.MessageBoardEntries (ClinicID, Scope, SenderName, BodyText, ActionRequired)
                VALUES (@C, @Scope, @Sender, @Body, @Act);",
                CommandType.Text,
                new SqlParameter("@C", CurrentClinicId),
                new SqlParameter("@Scope", ddlScope.SelectedValue),
                new SqlParameter("@Sender", Convert.ToString(Session["FullName"] ?? "Staff")),
                new SqlParameter("@Body", txtNewMessage.Text.Trim()),
                new SqlParameter("@Act", chkActionReq.Checked));

            txtNewMessage.Text = string.Empty;
            chkActionReq.Checked = false;
            LoadBoard();
        }
    }
}