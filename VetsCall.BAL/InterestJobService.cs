using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class InterestJobService
    {
        public void RunMonthlyInterest(int clinicId, decimal pct = 2.0m, int overdueDays = 30) =>
            SqlHelper.ExecuteNonQuery("dbo.usp_GenerateOverdueInterestDebitNotes", CommandType.StoredProcedure,
                new SqlParameter("@ClinicID", clinicId), new SqlParameter("@InterestPct", pct), new SqlParameter("@OverdueDays", overdueDays));
    }
}