using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class VitalsService
    {
        public DataTable GetTrend(int patientId) =>
            SqlHelper.ExecuteDataTable("dbo.usp_GetVitalsTrend", CommandType.StoredProcedure, new SqlParameter("@PatientID", patientId));
    }
}