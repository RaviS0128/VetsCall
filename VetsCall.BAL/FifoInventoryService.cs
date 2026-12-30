using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class FifoInventoryService
    {
        public void Dispense(int clinicId, int itemId, decimal qty, string refDoc, int userId) =>
            SqlHelper.ExecuteNonQuery("dbo.usp_DispenseStockFIFO", CommandType.StoredProcedure,
                new SqlParameter("@ClinicID", clinicId), new SqlParameter("@ItemID", itemId),
                new SqlParameter("@QtyRequired", qty), new SqlParameter("@ReferenceDoc", refDoc), new SqlParameter("@UserID", userId));
    }
}