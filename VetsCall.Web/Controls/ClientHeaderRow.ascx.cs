using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.Web.Controls
{
    public partial class ClientHeaderRow : System.Web.UI.UserControl
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["ActiveClientID"] == null) return;
            DataTable dt = SqlHelper.ExecuteDataTable("SELECT CONCAT(FirstName,' ',LastName) AS N, PhonePrimary, Email, CurrentBalance FROM dbo.Clients WHERE ClientID=@C",
                CommandType.Text, new SqlParameter("@C", Session["ActiveClientID"]));
            if (dt.Rows.Count == 0) return;
            litName.Text = dt.Rows[0]["N"].ToString();
            litContact.Text = $"{dt.Rows[0]["PhonePrimary"]} · {dt.Rows[0]["Email"]}";
            litBalance.Text = Convert.ToDecimal(dt.Rows[0]["CurrentBalance"]).ToString("N2");
        }
    }
}