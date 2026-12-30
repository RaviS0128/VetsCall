using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;

namespace VetsCall.BAL
{
    public class EmrService
    {
        public long SaveSoap(long recordId, string section, string content, int authorId, int clinicianId)
        {
            DataTable dt = SqlHelper.ExecuteDataTable("dbo.usp_SaveSoapEntry", CommandType.StoredProcedure,
                new SqlParameter("@MedicalRecordID", recordId), new SqlParameter("@SectionCode", section),
                new SqlParameter("@ContentText", content), new SqlParameter("@AuthorID", authorId),
                new SqlParameter("@ClinicianID", clinicianId));
            return System.Convert.ToInt64(dt.Rows[0]["SoapEntryID"]);
        }

        public void LockExpiredRecords(int hours = 72) =>
            SqlHelper.ExecuteNonQuery("dbo.usp_LockExpiredMedicalRecords", CommandType.StoredProcedure,
                new SqlParameter("@DefaultLockHours", hours));
    }
}