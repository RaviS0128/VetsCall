using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class LabReportService
    {
        public DataTable CreateOrder(int clinicId, long recordId, int patientId, int itemId, int userId) =>
            SqlHelper.ExecuteDataTable("dbo.usp_CreateLabOrderWithReqId", CommandType.StoredProcedure,
                new SqlParameter("@ClinicID", clinicId), new SqlParameter("@MedicalRecordID", recordId),
                new SqlParameter("@PatientID", patientId), new SqlParameter("@ItemID", itemId), new SqlParameter("@OrderedBy", userId));

        public void Approve(long orderId, int userId) =>
            SqlHelper.ExecuteNonQuery("dbo.usp_ApproveAndPostLabReport", CommandType.StoredProcedure,
                new SqlParameter("@LabOrderID", orderId), new SqlParameter("@ApprovedBy", userId));
    }
}