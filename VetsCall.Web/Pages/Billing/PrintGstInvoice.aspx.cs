using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.Web.Pages.Billing
{
    public partial class PrintGstInvoice : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            string grp = Request.QueryString["grp"];
            gvDual.DataSource = SqlHelper.ExecuteDataTable("SELECT InvoiceNumber, InvoiceCategory, GrandTotal, InvoiceDate FROM dbo.Invoices WHERE ParentCheckoutGroup=@G", CommandType.Text, new SqlParameter("@G", grp ?? (object)DBNull.Value));
            gvDual.DataBind();
        }
    }
}