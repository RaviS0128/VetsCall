using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class PaymentService
    {
        public void RecordPayment(int clinicId, int clientId, long invoiceId, string mode, decimal amount, string refNo, int userId) =>
            SqlHelper.ExecuteNonQuery("dbo.usp_RecordMultiTenderPayment", CommandType.StoredProcedure,
                new SqlParameter("@ClinicID", clinicId), new SqlParameter("@ClientID", clientId),
                new SqlParameter("@InvoiceID", invoiceId), new SqlParameter("@PaymentMode", mode),
                new SqlParameter("@Amount", amount), new SqlParameter("@RefNo", refNo ?? ""), new SqlParameter("@UserID", userId));
    }
}