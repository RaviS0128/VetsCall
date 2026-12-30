using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class MembershipService
    {
        public void TopUp(int cardId, decimal amount, int userId) =>
            SqlHelper.ExecuteNonQuery("dbo.usp_TopUpMembershipCard", CommandType.StoredProcedure,
                new SqlParameter("@CardID", cardId), new SqlParameter("@Amount", amount), new SqlParameter("@UserID", userId));

        public void Redeem(int cardId, decimal amount, long invoiceId, int userId) =>
            SqlHelper.ExecuteNonQuery("dbo.usp_RedeemMembershipCard", CommandType.StoredProcedure,
                new SqlParameter("@CardID", cardId), new SqlParameter("@Amount", amount), new SqlParameter("@InvoiceID", invoiceId), new SqlParameter("@UserID", userId));
    }
}