using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class TreatmentPlanService
    {
        public void MoveToCart(long planId) =>
            SqlHelper.ExecuteNonQuery("dbo.usp_ConvertPlanToCart", CommandType.StoredProcedure, new SqlParameter("@PlanID", planId));

        public void Recalculate(long planId, decimal extraDiscPct = 0) =>
            SqlHelper.ExecuteNonQuery("dbo.usp_ApplyDiscountsAndTotals", CommandType.StoredProcedure,
                new SqlParameter("@PlanID", planId), new SqlParameter("@ExtraDiscPct", extraDiscPct));
    }
}