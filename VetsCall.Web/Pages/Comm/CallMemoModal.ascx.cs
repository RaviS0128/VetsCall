using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.Web.Pages.Comm
{
    public partial class CallMemoModal : System.Web.UI.UserControl
    {
        protected void btnLogMemo_Click(object sender, EventArgs e)
        {
            SqlHelper.ExecuteNonQuery("INSERT INTO dbo.CallMemos (ClinicID, ClientID, MemoText, CreatedBy) VALUES (@C,@Cl,@M,@U)",
                CommandType.Text, new SqlParameter("@C", Session["ClinicID"] ?? 1), new SqlParameter("@Cl", Session["ActiveClientID"] ?? 1),
                new SqlParameter("@M", txtMemo.Text.Trim()), new SqlParameter("@U", Session["UserID"] ?? 1));
            txtMemo.Text = "";
        }
    }
}