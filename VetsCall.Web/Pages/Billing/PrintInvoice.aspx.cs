using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.Web.Pages.Billing
{
    public partial class PrintInvoice : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            long id = long.TryParse(Request.QueryString["id"], out long x) ? x : 1;
            gvLines.DataSource = SqlHelper.ExecuteDataTable("SELECT Description, HsnSacCode, Quantity, TaxableValue, CgstAmount, SgstAmount, IgstAmount, LineTotal FROM dbo.InvoiceItems WHERE InvoiceID=@I", CommandType.Text, new SqlParameter("@I", id));
            gvLines.DataBind();
        }
    }
}