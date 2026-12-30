using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class PurchaseOrderService
    {
        public DataTable GetAutoBuyList(int clinicId) =>
            SqlHelper.ExecuteDataTable("dbo.usp_GenerateAutoBuyList", CommandType.StoredProcedure, new SqlParameter("@ClinicID", clinicId));
    }
}