using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class AppointmentService
    {
        public bool IsSlotAvailable(int clinicId, int doctorId, DateTime start, DateTime end)
        {
            DataTable dt = SqlHelper.ExecuteDataTable("dbo.usp_CheckSlotAvailability", CommandType.StoredProcedure,
                new SqlParameter("@ClinicID", clinicId), new SqlParameter("@DoctorID", doctorId),
                new SqlParameter("@StartDT", start), new SqlParameter("@EndDT", end));
            return Convert.ToInt32(dt.Rows[0]["ConflictCount"]) == 0;
        }

        public long Book(int clinicId, int clientId, int patientId, int doctorId, DateTime start, DateTime end, string reason, int userId)
        {
            DataTable dt = SqlHelper.ExecuteDataTable("dbo.usp_BookAppointment", CommandType.StoredProcedure,
                new SqlParameter("@ClinicID", clinicId), new SqlParameter("@ClientID", clientId),
                new SqlParameter("@PatientID", patientId), new SqlParameter("@DoctorID", doctorId),
                new SqlParameter("@StartDT", start), new SqlParameter("@EndDT", end),
                new SqlParameter("@Reason", reason), new SqlParameter("@CreatedBy", userId));
            return Convert.ToInt64(dt.Rows[0]["AppointmentID"]);
        }
    }
}