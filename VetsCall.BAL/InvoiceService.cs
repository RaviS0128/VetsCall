using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class InvoiceService
    {
        public DataTable GetInvoices(int clinicId) =>
            SqlHelper.ExecuteDataTable("SELECT InvoiceID, InvoiceNumber, InvoiceCategory, InvoiceDate, GrandTotal, PaidAmount, PaymentStatus FROM dbo.Invoices WHERE ClinicID=@C AND IsCancelled=0 ORDER BY InvoiceDate DESC",
                CommandType.Text, new SqlParameter("@C", clinicId));
    }
}