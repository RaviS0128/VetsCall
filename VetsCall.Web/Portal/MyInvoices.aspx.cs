using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.Web.Portal
{
    public partial class MyInvoices : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvInv.DataSource = SqlHelper.ExecuteDataTable("SELECT InvoiceNumber, InvoiceDate, GrandTotal, PaidAmount, PaymentStatus FROM dbo.Invoices WHERE ClientID=@C AND IsCancelled=0", CommandType.Text, new SqlParameter("@C", Session["ClientPortalID"] ?? 1)); gvInv.DataBind(); }
        }
    }
}