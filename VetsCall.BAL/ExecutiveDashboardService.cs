using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class ExecutiveDashboardService
    {
        public DataTable GetKpis(int? clinicId, DateTime from, DateTime to) =>
            SqlHelper.ExecuteDataTable("dbo.usp_GetClinicPerformanceDashboard", CommandType.StoredProcedure,
                new SqlParameter("@ClinicID", clinicId.HasValue ? (object)clinicId.Value : DBNull.Value),
                new SqlParameter("@FromDate", from.Date), new SqlParameter("@ToDate", to.Date));
    }
}