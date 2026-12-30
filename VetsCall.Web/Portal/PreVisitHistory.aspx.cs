using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.Web.Portal
{
    public partial class PreVisitHistory : System.Web.UI.Page
    {
        protected void btnSubmit_Click(object sender, EventArgs e)
        {
            SqlHelper.ExecuteNonQuery("INSERT INTO dbo.ClientCommunications (ClinicID, ClientID, Channel, Direction, Subject, BodyText) VALUES (1,@C,'PORTAL','IN','Pre-Visit History',@B)",
                CommandType.Text, new SqlParameter("@C", Session["ClientPortalID"] ?? 1), new SqlParameter("@B", txtSymptoms.Text.Trim()));
            litStatus.Text = "<div class='vc-alert-ok'>Pre-visit form sent to your veterinarian.</div>";
        }
    }
}