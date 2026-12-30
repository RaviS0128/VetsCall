using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class ReconciliationService
    {
        public DataTable GetShiftSummary(int clinicId, DateTime date) =>
            SqlHelper.ExecuteDataTable("dbo.usp_ReconcileShiftPayments", CommandType.StoredProcedure,
                new SqlParameter("@ClinicID", clinicId), new SqlParameter("@ShiftDate", date.Date));
    }
}