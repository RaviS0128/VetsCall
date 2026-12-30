using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class WarehouseService
    {
        public DataTable Dispatch(int cwId, int toClinicId, long poId, int partnerId, string awb, int userId) =>
            SqlHelper.ExecuteDataTable("dbo.usp_DispatchFromWarehouse", CommandType.StoredProcedure,
                new SqlParameter("@WarehouseID", cwId), new SqlParameter("@ToClinicID", toClinicId),
                new SqlParameter("@PoID", poId), new SqlParameter("@PartnerID", partnerId),
                new SqlParameter("@AwB", awb), new SqlParameter("@UserID", userId));
    }
}