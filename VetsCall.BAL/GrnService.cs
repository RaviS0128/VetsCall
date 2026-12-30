using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class GrnService
    {
        public void ReceiveBatch(int clinicId, long grnId, int itemId, string batch, DateTime expiry, decimal qty, decimal cost, decimal mrp, int userId) =>
            SqlHelper.ExecuteNonQuery("dbo.usp_ReceiveGRNBatch", CommandType.StoredProcedure,
                new SqlParameter("@ClinicID", clinicId), new SqlParameter("@GrnID", grnId), new SqlParameter("@ItemID", itemId),
                new SqlParameter("@BatchNo", batch), new SqlParameter("@ExpiryDate", expiry.Date), new SqlParameter("@Qty", qty),
                new SqlParameter("@UnitCost", cost), new SqlParameter("@Mrp", mrp), new SqlParameter("@UserID", userId));
    }
}