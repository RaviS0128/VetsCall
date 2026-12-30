using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class VaccineService
    {
        public void ScheduleBooster(int clinicId, int clientId, int patientId, int itemId, DateTime givenDate) =>
            SqlHelper.ExecuteNonQuery("dbo.usp_CreateVaccineBoosterReminder", CommandType.StoredProcedure,
                new SqlParameter("@ClinicID", clinicId), new SqlParameter("@ClientID", clientId),
                new SqlParameter("@PatientID", patientId), new SqlParameter("@ItemID", itemId), new SqlParameter("@GivenDate", givenDate.Date));
    }
}