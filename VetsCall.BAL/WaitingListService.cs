using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class WaitingListService
    {
        public DataTable GetQueue(int clinicId) =>
            SqlHelper.ExecuteDataTable("dbo.usp_GetWaitingListByClinic", CommandType.StoredProcedure, new SqlParameter("@ClinicID", clinicId));

        public void ToggleCartReady(int appointmentId, int clinicId, int userId) =>
            SqlHelper.ExecuteNonQuery("dbo.usp_ToggleCartReadyFlag", CommandType.StoredProcedure,
                new SqlParameter("@AppointmentID", appointmentId), new SqlParameter("@ClinicID", clinicId), new SqlParameter("@UserID", userId));
    }
}