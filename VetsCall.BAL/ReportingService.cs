using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class ReportingService
    {
        public DataTable GetFinancialSnapshot(int? clinicId, DateTime from, DateTime to) =>
            SqlHelper.ExecuteDataTable("dbo.usp_GetFinancialSnapshot", CommandType.StoredProcedure,
                new SqlParameter("@ClinicID", clinicId.HasValue ? (object)clinicId.Value : DBNull.Value),
                new SqlParameter("@FromDate", from.Date), new SqlParameter("@ToDate", to.Date));

        public DataTable GetArAgeing(int? clinicId) =>
            SqlHelper.ExecuteDataTable("dbo.usp_GetArAgeingReport", CommandType.StoredProcedure,
                new SqlParameter("@ClinicID", clinicId.HasValue ? (object)clinicId.Value : DBNull.Value));
    }
}