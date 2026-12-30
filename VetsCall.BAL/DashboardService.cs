using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class DashboardService
    {
        public DataTable GetPatientHeader(int clientId, int patientId) =>
            SqlHelper.ExecuteDataTable("dbo.usp_GetActiveDashboardSummary", CommandType.StoredProcedure,
                new SqlParameter("@ClientID", clientId), new SqlParameter("@PatientID", patientId));

        public void TransferOwnership(int patientId, int fromClientId, int toClientId, decimal pct, int userId) =>
            SqlHelper.ExecuteNonQuery("dbo.usp_TransferPatientOwnership", CommandType.StoredProcedure,
                new SqlParameter("@PatientID", patientId), new SqlParameter("@FromClientID", fromClientId),
                new SqlParameter("@ToClientID", toClientId), new SqlParameter("@OwnershipPct", pct),
                new SqlParameter("@UserID", userId));
    }
}