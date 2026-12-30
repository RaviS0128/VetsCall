using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class ComplianceService
    {
        public DataTable GetDueList(int clinicId, DateTime from, DateTime to) =>
            SqlHelper.ExecuteDataTable("dbo.usp_GetComplianceDueList", CommandType.StoredProcedure,
                new SqlParameter("@ClinicID", clinicId), new SqlParameter("@FromDate", from.Date), new SqlParameter("@ToDate", to.Date));
    }
}