using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class StockTransferService
    {
        public void AcceptTransfer(long trId, decimal acceptedQty, int userId) =>
            SqlHelper.ExecuteNonQuery("dbo.usp_ProcessClinicTransfer", CommandType.StoredProcedure,
                new SqlParameter("@TrID", trId), new SqlParameter("@AcceptedQty", acceptedQty), new SqlParameter("@UserID", userId));
    }
}