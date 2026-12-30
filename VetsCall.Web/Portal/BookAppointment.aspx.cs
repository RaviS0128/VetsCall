using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.Web.Portal
{
    public partial class BookAppointment : System.Web.UI.Page
    {
        protected void btnReq_Click(object sender, EventArgs e)
        {
            SqlHelper.ExecuteNonQuery("INSERT INTO dbo.PortalRequests (ClinicID, ClientID, RequestType, PreferredDate, Details) VALUES (1,@C,'APPOINTMENT',@D,@Txt)",
                CommandType.Text, new SqlParameter("@C", Session["ClientPortalID"] ?? 1), new SqlParameter("@D", DateTime.Parse(txtDate.Text)), new SqlParameter("@Txt", txtReason.Text.Trim()));
            litStatus.Text = "<div class='vc-alert-ok'>Appointment request sent to clinic reception!</div>";
        }
    }
}