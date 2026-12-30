using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Billing
{
    public partial class OpenInvoicesPayments : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "BILLING.INVOICES.VIEW";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) LoadData();
        }

        private void LoadData()
        {
            gvInvoices.DataSource = SqlHelper.ExecuteDataTable(
                "SELECT InvoiceID, InvoiceNumber, InvoiceCategory, InvoiceDate, GrandTotal, PaidAmount, PaymentStatus FROM dbo.Invoices WHERE ClinicID=@C AND IsCancelled=0 ORDER BY InvoiceDate DESC",
                CommandType.Text, new SqlParameter("@C", CurrentClinicId));
            gvInvoices.DataBind();

            int clientId = Convert.ToInt32(Session["ActiveClientID"] ?? 0);
            rptCredits.DataSource = SqlHelper.ExecuteDataTable(
                "SELECT CreditCategory, SUM(AmountDelta) AS TotalAmt FROM dbo.ClientCreditAccounts WHERE ClientID=@Cl GROUP BY CreditCategory",
                CommandType.Text, new SqlParameter("@Cl", clientId));
            rptCredits.DataBind();
        }

        protected void gvInvoices_RowCommand(object sender, System.Web.UI.WebControls.GridViewCommandEventArgs e)
        {
            if (e.CommandName != "PayFull") return;
            int idx = Convert.ToInt32(e.CommandArgument);
            string invNo = gvInvoices.Rows[idx].Cells[0].Text;
            decimal net = Convert.ToDecimal(gvInvoices.Rows[idx].Cells[3].Text);

            SqlHelper.ExecuteInTransaction((conn, tx) =>
            {
                SqlHelper.ExecuteNonQuery("UPDATE dbo.Invoices SET PaidAmount=GrandTotal, PaymentStatus='PAID' WHERE InvoiceNumber=@No",
                    CommandType.Text, conn, tx, new SqlParameter("@No", invNo));
                SqlHelper.ExecuteNonQuery(@"INSERT INTO dbo.Payments (ClinicID, ClientID, PaymentMode, Amount, ReferenceNo, ReceivedBy)
                    VALUES (@C, @Cl, 'UPI/CARD', @Amt, @No, @Uid)", CommandType.Text, conn, tx,
                    new SqlParameter("@C", CurrentClinicId), new SqlParameter("@Cl", Session["ActiveClientID"] ?? (object)DBNull.Value),
                    new SqlParameter("@Amt", net), new SqlParameter("@No", invNo), new SqlParameter("@Uid", CurrentUserId));
            });

            litStatus.Text = $"<div class='vc-alert-ok'>Payment of ₹{net:N2} recorded for {invNo}.</div>";
            LoadData();
        }
    }
}